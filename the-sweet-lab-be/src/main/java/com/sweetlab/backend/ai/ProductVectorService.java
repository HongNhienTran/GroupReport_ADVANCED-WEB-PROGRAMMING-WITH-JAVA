package com.sweetlab.backend.ai;

import com.sweetlab.backend.entity.NutritionFacts;
import com.sweetlab.backend.entity.NutritionTag;
import com.sweetlab.backend.entity.Product;
import com.sweetlab.backend.entity.ProductVariant;
import com.sweetlab.backend.enums.ProductStatus;
import com.sweetlab.backend.repository.ProductRepository;
import lombok.extern.slf4j.Slf4j;
import org.springframework.ai.document.Document;
import org.springframework.ai.embedding.EmbeddingModel;
import org.springframework.ai.vectorstore.SearchRequest;
import org.springframework.ai.vectorstore.SimpleVectorStore;
import org.springframework.boot.context.event.ApplicationReadyEvent;
import org.springframework.context.event.EventListener;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.*;
import java.util.stream.Collectors;

/**
 * Lưu trữ và tìm kiếm vector sản phẩm trực tiếp trong MariaDB (VECTOR + VEC_DISTANCE_COSINE),
 * có fallback sang SimpleVectorStore nếu chạy trên DB không hỗ trợ kiểu VECTOR (vd: H2 khi test).
 */
@Slf4j
@Service
public class ProductVectorService {

    private final EmbeddingModel embeddingModel;
    private final ProductRepository productRepository;
    private final JdbcTemplate jdbcTemplate;
    private final SimpleVectorStore fallbackStore;

    private volatile boolean mariaDbVectorReady = false;
    private volatile boolean fallbackIndexed = false;

    public ProductVectorService(
            EmbeddingModel embeddingModel,
            ProductRepository productRepository,
            JdbcTemplate jdbcTemplate
    ) {
        this.embeddingModel = embeddingModel;
        this.productRepository = productRepository;
        this.jdbcTemplate = jdbcTemplate;
        this.fallbackStore = SimpleVectorStore.builder(embeddingModel).build();
    }

    @EventListener(ApplicationReadyEvent.class)
    @Transactional(readOnly = true)
    public void indexActiveProductsOnStartup() {
        try {
            initVectorTableIfSupported();
            reindexAll();
        } catch (Exception ex) {
            log.warn("Deferred product vector indexing due to startup error: {}", ex.getMessage());
        }
    }

    private void initVectorTableIfSupported() {
        if (mariaDbVectorReady) {
            return;
        }
        try {
            int dims = Math.max(1, embeddingModel.dimensions());
            String ddl = """
                    CREATE TABLE IF NOT EXISTS product_vectors (
                        product_id BIGINT NOT NULL PRIMARY KEY,
                        content TEXT NOT NULL,
                        content_hash VARCHAR(64) NOT NULL,
                        embedding VECTOR(%d) NOT NULL,
                        updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
                        VECTOR INDEX idx_product_vectors_embedding (embedding) DISTANCE=cosine
                    )
                    """.formatted(dims);
            jdbcTemplate.execute(ddl);
            mariaDbVectorReady = true;
            log.info("MariaDB native product_vectors table is ready (VECTOR({}))", dims);
        } catch (Exception ex) {
            mariaDbVectorReady = false;
            log.warn("MariaDB native VECTOR not available ({}), using in-memory fallback.", ex.getMessage());
        }
    }

    @Transactional(readOnly = true)
    public synchronized void reindexAll() {
        initVectorTableIfSupported();
        List<Product> activeProducts = productRepository.findAll().stream()
                .filter(p -> p.getStatus() == ProductStatus.ACTIVE)
                .toList();

        if (!mariaDbVectorReady) {
            if (!activeProducts.isEmpty()) {
                fallbackStore.add(activeProducts.stream().map(this::toDocument).toList());
                fallbackIndexed = true;
                log.info("Indexed {} active products into in-memory fallback SimpleVectorStore", activeProducts.size());
            }
            return;
        }

        Map<Long, String> existingHashes = new HashMap<>();
        jdbcTemplate.query(
                "SELECT product_id, content_hash FROM product_vectors",
                rs -> {
                    existingHashes.put(rs.getLong("product_id"), rs.getString("content_hash"));
                }
        );

        Set<Long> activeIds = new HashSet<>();
        int upsertedCount = 0;

        for (Product product : activeProducts) {
            activeIds.add(product.getId());
            String content = buildEmbeddingText(product);
            String hash = sha256(content);
            if (hash.equals(existingHashes.get(product.getId()))) {
                continue;
            }
            upsertVectorRow(product.getId(), content, hash);
            upsertedCount++;
        }

        int deletedCount = 0;
        for (Long existingId : existingHashes.keySet()) {
            if (!activeIds.contains(existingId)) {
                jdbcTemplate.update("DELETE FROM product_vectors WHERE product_id = ?", existingId);
                deletedCount++;
            }
        }

        log.info("MariaDB product_vectors sync completed: totalActive={}, upserted={}, deleted={}",
                activeProducts.size(), upsertedCount, deletedCount);
    }

    public void upsertProduct(Product product) {
        if (product == null || product.getId() == null) {
            return;
        }
        try {
            if (product.getStatus() != ProductStatus.ACTIVE) {
                deleteProduct(product.getId());
                return;
            }
            initVectorTableIfSupported();
            if (!mariaDbVectorReady) {
                fallbackStore.add(List.of(toDocument(product)));
                fallbackIndexed = true;
                return;
            }
            String content = buildEmbeddingText(product);
            String hash = sha256(content);
            upsertVectorRow(product.getId(), content, hash);
            log.debug("Upserted vector for productId={} into MariaDB", product.getId());
        } catch (Exception ex) {
            log.warn("Failed to sync vector for productId={}: {}", product.getId(), ex.getMessage());
        }
    }

    public void deleteProduct(Long productId) {
        if (productId == null || !mariaDbVectorReady) {
            return;
        }
        try {
            jdbcTemplate.update("DELETE FROM product_vectors WHERE product_id = ?", productId);
        } catch (Exception ex) {
            log.warn("Failed to delete vector for productId={}: {}", productId, ex.getMessage());
        }
    }

    public List<Long> searchSimilarProductIds(String query, int topK) {
        if (query == null || query.isBlank() || topK <= 0) {
            return List.of();
        }
        initVectorTableIfSupported();
        if (mariaDbVectorReady) {
            try {
                float[] queryVector = embeddingModel.embed(query);
                String vectorLiteral = toVectorLiteral(queryVector);
                List<Long> ids = jdbcTemplate.queryForList(
                        "SELECT product_id FROM product_vectors ORDER BY VEC_DISTANCE_COSINE(embedding, VEC_FromText(?)) LIMIT ?",
                        Long.class,
                        vectorLiteral,
                        topK
                );
                if (!ids.isEmpty()) {
                    return ids;
                }
                reindexAll();
                return jdbcTemplate.queryForList(
                        "SELECT product_id FROM product_vectors ORDER BY VEC_DISTANCE_COSINE(embedding, VEC_FromText(?)) LIMIT ?",
                        Long.class,
                        vectorLiteral,
                        topK
                );
            } catch (Exception ex) {
                log.warn("MariaDB vector search failed, falling back to in-memory: {}", ex.getMessage());
            }
        }

        if (!fallbackIndexed) {
            reindexAll();
        }
        if (!fallbackIndexed) {
            return List.of();
        }
        List<Document> results = fallbackStore.similaritySearch(
                SearchRequest.builder().query(query).topK(topK).build()
        );
        if (results == null) {
            return List.of();
        }
        return results.stream()
                .map(doc -> doc.getMetadata().get("productId"))
                .filter(Number.class::isInstance)
                .map(val -> ((Number) val).longValue())
                .distinct()
                .toList();
    }

    private void upsertVectorRow(Long productId, String content, String hash) {
        float[] vector = embeddingModel.embed(content);
        String vectorLiteral = toVectorLiteral(vector);
        String sql = """
                INSERT INTO product_vectors (product_id, content, content_hash, embedding)
                VALUES (?, ?, ?, VEC_FromText(?))
                ON DUPLICATE KEY UPDATE
                    content = VALUES(content),
                    content_hash = VALUES(content_hash),
                    embedding = VALUES(embedding),
                    updated_at = CURRENT_TIMESTAMP
                """;
        jdbcTemplate.update(sql, productId, content, hash, vectorLiteral);
    }

    private String buildEmbeddingText(Product product) {
        String tags = product.getNutritionTags().stream()
                .map(NutritionTag::getName)
                .collect(Collectors.joining(", "));

        String allergens = product.getAllergens().stream()
                .map(Enum::name)
                .collect(Collectors.joining(", "));

        BigDecimal minPrice = product.getVariants().stream()
                .filter(ProductVariant::isActive)
                .map(ProductVariant::getPrice)
                .min(BigDecimal::compareTo)
                .orElse(BigDecimal.ZERO);

        NutritionFacts nf = product.getNutritionFacts();
        String nutritionSummary = nf == null
                ? ""
                : String.format(
                        "Calories: %.1f kcal, Sugar: %.1fg, Protein: %.1fg, Carb: %.1fg, Fiber: %.1fg, Fat: %.1fg",
                        nf.getCalories(), nf.getSugarG(), nf.getProteinG(), nf.getCarbG(), nf.getFiberG(), nf.getFatG()
                );

        return String.format(
                "Tên: %s. Danh mục: %s. Thương hiệu: %s. Giá từ: %s VND. Nhãn dinh dưỡng: %s. Dị ứng: %s. Thành phần: %s. Mô tả: %s. %s",
                product.getName(),
                product.getCategory().getName(),
                product.getBrand().getName(),
                minPrice.toPlainString(),
                tags.isEmpty() ? "Không" : tags,
                allergens.isEmpty() ? "Không" : allergens,
                product.getIngredients() != null ? product.getIngredients() : "",
                product.getDescription() != null ? product.getDescription() : "",
                nutritionSummary
        );
    }

    private Document toDocument(Product product) {
        return new Document(
                "product-" + product.getId(),
                buildEmbeddingText(product),
                Map.of(
                        "productId", product.getId(),
                        "slug", product.getSlug(),
                        "categoryId", product.getCategory().getId()
                )
        );
    }

    private String toVectorLiteral(float[] vector) {
        StringBuilder sb = new StringBuilder("[");
        for (int i = 0; i < vector.length; i++) {
            if (i > 0) sb.append(',');
            sb.append(vector[i]);
        }
        sb.append(']');
        return sb.toString();
    }

    private String sha256(String input) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256");
            byte[] digest = md.digest(input.getBytes(StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder(digest.length * 2);
            for (byte b : digest) {
                hex.append(String.format("%02x", b));
            }
            return hex.toString();
        } catch (Exception ex) {
            return String.valueOf(input.hashCode());
        }
    }
}
