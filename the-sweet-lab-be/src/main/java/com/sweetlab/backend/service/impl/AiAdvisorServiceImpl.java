package com.sweetlab.backend.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.sweetlab.backend.dto.request.AiAdvisorRequest;
import com.sweetlab.backend.dto.response.AiAdvisorResponse;
import com.sweetlab.backend.dto.response.ProductSummaryResponse;
import com.sweetlab.backend.entity.NutritionTag;
import com.sweetlab.backend.entity.Product;
import com.sweetlab.backend.enums.ProductStatus;
import com.sweetlab.backend.mapper.ProductMapper;
import com.sweetlab.backend.repository.ProductRepository;
import com.sweetlab.backend.service.AiAdvisorService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.ai.chat.client.ChatClient;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.util.StringUtils;
import org.springframework.web.client.RestClient;

import java.util.*;
import java.util.stream.Collectors;

@Slf4j
@Service
@RequiredArgsConstructor
public class AiAdvisorServiceImpl implements AiAdvisorService {

    private static final String DISCLAIMER =
            "Kết quả và gợi ý từ AI chỉ mang tính tham khảo dinh dưỡng, không thay thế tư vấn hoặc chẩn đoán y khoa.";

    private final ChatClient.Builder chatClientBuilder;
    private final ProductRepository productRepository;
    private final ProductMapper productMapper;
    private final ObjectMapper objectMapper;

    @Value("${app.ai.api-key:}")
    private String aiApiKey;

    @Value("${app.ai.base-url:https://api.groq.com/openai}")
    private String aiBaseUrl;

    @Value("${app.ai.vision-model:meta-llama/llama-4-scout-17b-16e-instruct}")
    private String visionModel;

    @Value("${app.ai.gemini-api-key:}")
    private String geminiApiKey;

    @Value("${app.ai.gemini-model:gemini-2.0-flash}")
    private String geminiModel;

    @Override
    @Transactional(readOnly = true)
    public AiAdvisorResponse analyze(AiAdvisorRequest request) {
        Metrics metrics = calculateMetrics(request);

        List<Product> activeProducts = productRepository.findAll().stream()
                .filter(p -> p.getStatus() == ProductStatus.ACTIVE)
                .toList();

        String catalogContext = activeProducts.stream()
                .limit(20)
                .map(p -> p.getName() + " (" +
                        p.getNutritionTags().stream().map(NutritionTag::getName).collect(Collectors.joining(", ")) +
                        ")")
                .collect(Collectors.joining("; "));

        boolean hasImage = StringUtils.hasText(request.getImageBase64());
        AiResult aiResult = null;
        String providerUsed = "Nutrition Engine";

        if (hasImage) {
            if (StringUtils.hasText(geminiApiKey)) {
                aiResult = callGemini(request, metrics, catalogContext, true);
                if (aiResult != null) providerUsed = "Gemini Vision AI";
            }
            if (aiResult == null && StringUtils.hasText(aiApiKey)) {
                aiResult = callOpenAiCompatibleVision(request, metrics, catalogContext);
                if (aiResult != null) providerUsed = "Vision AI (" + visionModel + ")";
            }
        }

        if (aiResult == null && StringUtils.hasText(geminiApiKey)) {
            aiResult = callGemini(request, metrics, catalogContext, false);
            if (aiResult != null) providerUsed = "Gemini AI";
        }

        if (aiResult == null && StringUtils.hasText(aiApiKey)) {
            aiResult = callSpringAiText(request, metrics, catalogContext);
            if (aiResult != null) providerUsed = "Sweetie AI";
        }

        if (aiResult == null) {
            aiResult = buildFallbackResult(request, metrics, hasImage);
            providerUsed = "Sweet Lab Nutrition Engine";
        }

        List<ProductSummaryResponse> suggestedProducts = matchProducts(
                activeProducts,
                aiResult.keywords(),
                request.getGoal()
        );

        return AiAdvisorResponse.builder()
                .bmi(metrics.bmi())
                .bmiCategory(metrics.bmiCategory())
                .bmr(metrics.bmr())
                .tdee(metrics.tdee())
                .targetCalories(metrics.targetCalories())
                .proteinGrams(metrics.proteinGrams())
                .carbsGrams(metrics.carbsGrams())
                .fatGrams(metrics.fatGrams())
                .summary(aiResult.summary())
                .recommendations(aiResult.recommendations())
                .photoAnalysis(aiResult.photoAnalysis())
                .suggestedKeywords(aiResult.keywords())
                .suggestedProducts(suggestedProducts)
                .disclaimer(DISCLAIMER)
                .aiProvider(providerUsed)
                .build();
    }

    private Metrics calculateMetrics(AiAdvisorRequest req) {
        if (req.getHeightCm() == null || req.getWeightKg() == null) {
            return new Metrics(null, null, null, null, null, null, null, null);
        }
        double heightM = req.getHeightCm() / 100.0;
        double bmi = Math.round((req.getWeightKg() / (heightM * heightM)) * 10.0) / 10.0;

        String category;
        if (bmi < 18.5) category = "Thiếu cân";
        else if (bmi < 23.0) category = "Bình thường (Chuẩn Á Đông)";
        else if (bmi < 25.0) category = "Thừa cân nhẹ";
        else category = "Thừa cân / Béo phì";

        int age = req.getAge() != null ? req.getAge() : 25;
        boolean isFemale = "FEMALE".equalsIgnoreCase(req.getGender());
        double bmr = Math.round((10.0 * req.getWeightKg() + 6.25 * req.getHeightCm() - 5.0 * age + (isFemale ? -161 : 5)));

        double factor = switch (String.valueOf(req.getActivityLevel()).toUpperCase()) {
            case "LIGHT" -> 1.375;
            case "MODERATE" -> 1.55;
            case "ACTIVE" -> 1.725;
            case "VERY_ACTIVE" -> 1.9;
            default -> 1.2;
        };
        double tdee = Math.round(bmr * factor);

        String goal = String.valueOf(req.getGoal()).toUpperCase();
        int targetCalories = (int) Math.round(switch (goal) {
            case "LOSE_WEIGHT" -> Math.max(1200, tdee - 400);
            case "GAIN_MUSCLE" -> tdee + 300;
            case "LOW_SUGAR" -> Math.max(1200, tdee - 150);
            default -> tdee;
        });

        int protein = (int) Math.round((targetCalories * 0.28) / 4.0);
        int fat = (int) Math.round((targetCalories * 0.27) / 9.0);
        int carbs = (int) Math.round((targetCalories * 0.45) / 4.0);

        return new Metrics(bmi, category, bmr, tdee, targetCalories, protein, carbs, fat);
    }

    private String buildPrompt(AiAdvisorRequest req, Metrics m, String catalogContext, boolean includeImageHint) {
        String mode = StringUtils.hasText(req.getMode()) ? req.getMode() : "BMI_NUTRITION";
        StringBuilder sb = new StringBuilder();
        sb.append("Bạn là chuyên gia dinh dưỡng của The Sweet Lab (bánh kẹo organic, không đường, keto, ít calo).\n");
        sb.append("Chế độ khách hàng chọn: ").append(mode).append("\n");
        if (m.bmi() != null) {
            sb.append(String.format("Chỉ số: BMI=%.1f (%s), BMR=%.0f kcal, TDEE=%.0f kcal, Mục tiêu=%d kcal/ngày.\n",
                    m.bmi(), m.bmiCategory(), m.bmr(), m.tdee(), m.targetCalories()));
        }
        if (StringUtils.hasText(req.getGoal())) {
            sb.append("Mục tiêu: ").append(req.getGoal()).append("\n");
        }
        if (StringUtils.hasText(req.getNotes())) {
            sb.append("Ghi chú khách hàng: ").append(req.getNotes()).append("\n");
        }
        if (includeImageHint) {
            if ("MEAL_CHECK".equalsIgnoreCase(mode)) {
                sb.append("Khách hàng đang dùng chức năng SOI CALO BỮA ĂN từ ảnh chụp. BẮT BUỘC phải nhận diện từng món ăn trong ảnh, ước lượng khẩu phần và PHỎNG ĐOÁN SỐ CALO (kcal) cho từng món cũng như TỔNG CALO ƯỚC TÍNH của cả bữa ăn (ví dụ: ~480 - 550 kcal), kèm ước lượng Protein/Carb/Fat.\n");
            } else {
                sb.append("Khách hàng có đính kèm hình ảnh cơ thể. Hãy quan sát tổng quan về vóc dáng/tư thế một cách lịch sự, khách quan, mang tính tham khảo.\n");
            }
        }
        sb.append("Danh mục sản phẩm hiện có: ").append(catalogContext).append("\n\n");
        String photoDesc = "MEAL_CHECK".equalsIgnoreCase(mode)
                ? "Liệt kê từng món ăn trong ảnh kèm calo ước tính (kcal) và macro (Protein/Carb/Fat), sau đó nêu rõ Tổng calo ước tính của bữa ăn"
                : "Nhận xét chi tiết từ hình ảnh (hoặc chuỗi rỗng nếu không có ảnh)";
        String summaryDesc = "MEAL_CHECK".equalsIgnoreCase(mode)
                ? "Bắt đầu bằng tổng calo phỏng đoán của bữa ăn (ví dụ: Tổng calo ước tính: ~520 kcal), sau đó nhận xét ngắn gọn 1-2 câu về mức độ cân bằng dinh dưỡng"
                : "Nhận xét tổng quan ngắn gọn 2-3 câu bằng tiếng Việt";
        sb.append(String.format("""
                Hãy trả về DUY NHẤT một JSON object hợp lệ (không markdown, không giải thích thêm) theo mẫu:
                {
                  "summary": "%s",
                  "photoAnalysis": "%s",
                  "recommendations": ["Lời khuyên 1", "Lời khuyên 2", "Lời khuyên 3"],
                  "keywords": ["từ khóa 1", "từ khóa 2"]
                }
                """, summaryDesc, photoDesc));
        return sb.toString();
    }

    private AiResult callSpringAiText(AiAdvisorRequest req, Metrics m, String catalogContext) {
        try {
            String raw = chatClientBuilder.build()
                    .prompt()
                    .user(buildPrompt(req, m, catalogContext, false))
                    .call()
                    .content();
            return parseAiJson(raw);
        } catch (Exception ex) {
            log.warn("Spring AI text advisor failed: {}", ex.getMessage());
            return null;
        }
    }

    private AiResult callOpenAiCompatibleVision(AiAdvisorRequest req, Metrics m, String catalogContext) {
        try {
            String dataUrl = toDataUrl(req.getImageBase64(), req.getImageMimeType());
            String baseUrl = aiBaseUrl.endsWith("/") ? aiBaseUrl.substring(0, aiBaseUrl.length() - 1) : aiBaseUrl;
            String endpoint = baseUrl.endsWith("/v1") ? baseUrl + "/chat/completions" : baseUrl + "/v1/chat/completions";

            Map<String, Object> payload = Map.of(
                    "model", visionModel,
                    "temperature", 0.3,
                    "messages", List.of(Map.of(
                            "role", "user",
                            "content", List.of(
                                    Map.of("type", "text", "text", buildPrompt(req, m, catalogContext, true)),
                                    Map.of("type", "image_url", "image_url", Map.of("url", dataUrl))
                            )
                    ))
            );

            String response = RestClient.create().post()
                    .uri(endpoint)
                    .header("Authorization", "Bearer " + aiApiKey)
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(payload)
                    .retrieve()
                    .body(String.class);

            JsonNode root = objectMapper.readTree(response);
            String content = root.path("choices").path(0).path("message").path("content").asText("");
            return parseAiJson(content);
        } catch (Exception ex) {
            log.warn("OpenAI-compatible vision advisor failed: {}", ex.getMessage());
            return null;
        }
    }

    private AiResult callGemini(AiAdvisorRequest req, Metrics m, String catalogContext, boolean withImage) {
        try {
            String endpoint = "https://generativelanguage.googleapis.com/v1beta/models/"
                    + geminiModel + ":generateContent?key=" + geminiApiKey;

            List<Map<String, Object>> parts = new ArrayList<>();
            parts.add(Map.of("text", buildPrompt(req, m, catalogContext, withImage)));

            if (withImage) {
                String cleanBase64 = stripDataUrlPrefix(req.getImageBase64());
                String mimeType = StringUtils.hasText(req.getImageMimeType()) ? req.getImageMimeType() : "image/jpeg";
                parts.add(Map.of("inline_data", Map.of(
                        "mime_type", mimeType,
                        "data", cleanBase64
                )));
            }

            Map<String, Object> payload = Map.of(
                    "contents", List.of(Map.of("parts", parts)),
                    "generationConfig", Map.of("temperature", 0.3)
            );

            String response = RestClient.create().post()
                    .uri(endpoint)
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(payload)
                    .retrieve()
                    .body(String.class);

            JsonNode root = objectMapper.readTree(response);
            String content = root.path("candidates").path(0)
                    .path("content").path("parts").path(0).path("text").asText("");
            return parseAiJson(content);
        } catch (Exception ex) {
            log.warn("Gemini advisor failed (withImage={}): {}", withImage, ex.getMessage());
            return null;
        }
    }

    private AiResult parseAiJson(String raw) {
        if (!StringUtils.hasText(raw)) return null;
        try {
            String cleaned = raw.trim();
            if (cleaned.startsWith("```")) {
                cleaned = cleaned.replaceFirst("^```(?:json)?\\s*", "");
                cleaned = cleaned.replaceFirst("\\s*```$", "");
            }
            int firstBrace = cleaned.indexOf('{');
            int lastBrace = cleaned.lastIndexOf('}');
            if (firstBrace >= 0 && lastBrace > firstBrace) {
                cleaned = cleaned.substring(firstBrace, lastBrace + 1);
            }

            JsonNode node = objectMapper.readTree(cleaned);
            String summary = node.path("summary").asText("");
            String photoAnalysis = node.path("photoAnalysis").asText("");

            List<String> recommendations = new ArrayList<>();
            if (node.path("recommendations").isArray()) {
                node.path("recommendations").forEach(item -> {
                    if (StringUtils.hasText(item.asText())) recommendations.add(item.asText());
                });
            }

            List<String> keywords = new ArrayList<>();
            if (node.path("keywords").isArray()) {
                node.path("keywords").forEach(item -> {
                    if (StringUtils.hasText(item.asText())) keywords.add(item.asText());
                });
            }

            if (!StringUtils.hasText(summary)) return null;
            return new AiResult(summary, photoAnalysis, recommendations, keywords);
        } catch (Exception ex) {
            log.warn("Failed to parse AI JSON response: {}", ex.getMessage());
            return null;
        }
    }

    private AiResult buildFallbackResult(AiAdvisorRequest req, Metrics m, boolean hasImage) {
        String goal = String.valueOf(req.getGoal()).toUpperCase();
        List<String> tips = new ArrayList<>();
        List<String> keywords = new ArrayList<>();

        switch (goal) {
            case "LOSE_WEIGHT" -> {
                tips.add("Ưu tiên thực phẩm giàu chất xơ, protein và đồ ăn vặt ít calo dưới 150 kcal/khẩu phần.");
                tips.add("Hạn chế đường tinh luyện, thay bằng vị ngọt tự nhiên từ cỏ ngọt Stevia hoặc Erythritol.");
                tips.add("Uống đủ 2 - 2.5 lít nước mỗi ngày và duy trì vận động 30 phút.");
                keywords.addAll(List.of("keto", "ít calo", "không đường", "biscotti"));
            }
            case "GAIN_MUSCLE" -> {
                tips.add("Bổ sung đủ đạm (khoảng " + (m.proteinGrams() != null ? m.proteinGrams() : 120) + "g/ngày) chia đều 4-5 bữa.");
                tips.add("Kết hợp các loại hạt dinh dưỡng, hạnh nhân, bánh quy ngũ cốc vào bữa phụ trước/sau tập.");
                tips.add("Ngủ đủ 7-8 tiếng để cơ thể phục hồi và tổng hợp cơ bắp tốt nhất.");
                keywords.addAll(List.of("hạnh nhân", "biscotti", "protein", "chocolate"));
            }
            case "LOW_SUGAR" -> {
                tips.add("Chọn hoàn toàn các dòng bánh kẹo Sugar-Free, chỉ số đường huyết thấp (Low-GI).");
                tips.add("Đọc kỹ bảng thành phần dinh dưỡng, tránh siro bắp và đường mía tinh luyện.");
                tips.add("Chia nhỏ bữa ăn vặt lành mạnh để giữ đường huyết ổn định cả ngày.");
                keywords.addAll(List.of("không đường", "sugar-free", "keto", "gummies"));
            }
            default -> {
                tips.add("Duy trì cân bằng giữa đạm, tinh bột chậm và chất béo tốt từ các loại hạt.");
                tips.add("Sử dụng đồ ăn vặt organic vào bữa phụ chiều để tránh nạp quá nhiều năng lượng buổi tối.");
                tips.add("Theo dõi cân nặng và mức năng lượng mỗi tuần để điều chỉnh khẩu phần phù hợp.");
                keywords.addAll(List.of("organic", "chocolate", "cookies", "gummies"));
            }
        }

        String summary = m.bmi() != null
                ? String.format("Chỉ số BMI của bạn là %.1f (%s). Mức năng lượng mục tiêu gợi ý là %d kcal/ngày để đạt hiệu quả bền vững.",
                m.bmi(), m.bmiCategory(), m.targetCalories())
                : "Dựa trên mục tiêu dinh dưỡng của bạn, The Sweet Lab gợi ý chế độ ăn cân bằng, ưu tiên nguyên liệu organic và ít đường tinh luyện.";

        String photoNote = hasImage
                ? "Ảnh của bạn đã được tiếp nhận. Hiện hệ thống đang chạy ở chế độ phân tích dinh dưỡng tiêu chuẩn (chưa kích hoạt Vision AI key), bạn vẫn có thể tham khảo bộ chỉ số và thực đơn gợi ý bên dưới."
                : "";

        return new AiResult(summary, photoNote, tips, keywords);
    }

    private List<ProductSummaryResponse> matchProducts(
            List<Product> products,
            List<String> keywords,
            String goal
    ) {
        List<String> searchTerms = new ArrayList<>();
        if (keywords != null) {
            keywords.forEach(k -> searchTerms.add(k.toLowerCase(Locale.ROOT)));
        }
        if ("LOSE_WEIGHT".equalsIgnoreCase(goal) || "LOW_SUGAR".equalsIgnoreCase(goal)) {
            searchTerms.addAll(List.of("keto", "sugar", "không đường", "ít calo", "biscotti"));
        } else if ("GAIN_MUSCLE".equalsIgnoreCase(goal)) {
            searchTerms.addAll(List.of("hạnh nhân", "almond", "biscotti", "chocolate"));
        }

        return products.stream()
                .sorted((a, b) -> Integer.compare(scoreProduct(b, searchTerms), scoreProduct(a, searchTerms)))
                .limit(4)
                .map(productMapper::toSummary)
                .toList();
    }

    private int scoreProduct(Product p, List<String> terms) {
        int score = 0;
        String text = (p.getName() + " " +
                (p.getDescription() != null ? p.getDescription() : "") + " " +
                p.getNutritionTags().stream().map(NutritionTag::getName).collect(Collectors.joining(" ")))
                .toLowerCase(Locale.ROOT);
        for (String term : terms) {
            if (StringUtils.hasText(term) && text.contains(term)) {
                score += 2;
            }
        }
        return score;
    }

    private String toDataUrl(String base64OrDataUrl, String mimeType) {
        if (base64OrDataUrl.startsWith("data:")) {
            return base64OrDataUrl;
        }
        String mime = StringUtils.hasText(mimeType) ? mimeType : "image/jpeg";
        return "data:" + mime + ";base64," + base64OrDataUrl;
    }

    private String stripDataUrlPrefix(String base64OrDataUrl) {
        int commaIdx = base64OrDataUrl.indexOf(',');
        return commaIdx >= 0 ? base64OrDataUrl.substring(commaIdx + 1) : base64OrDataUrl;
    }

    private record Metrics(
            Double bmi,
            String bmiCategory,
            Double bmr,
            Double tdee,
            Integer targetCalories,
            Integer proteinGrams,
            Integer carbsGrams,
            Integer fatGrams
    ) {}

    private record AiResult(
            String summary,
            String photoAnalysis,
            List<String> recommendations,
            List<String> keywords
    ) {}
}
