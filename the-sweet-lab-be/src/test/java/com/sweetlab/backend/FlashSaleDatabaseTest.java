package com.sweetlab.backend;

import com.sweetlab.backend.dto.request.FlashSaleRequest;
import com.sweetlab.backend.dto.request.CartItemRequest;
import com.sweetlab.backend.dto.request.UpdateCartItemRequest;
import com.sweetlab.backend.dto.response.CartResponse;
import com.sweetlab.backend.dto.response.FlashSaleResponse;
import com.sweetlab.backend.enums.FlashSaleStatus;
import com.sweetlab.backend.exception.*;
import com.sweetlab.backend.service.FlashSaleService;
import com.sweetlab.backend.service.CartService;
import org.junit.jupiter.api.*;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.transaction.IllegalTransactionStateException;
import org.springframework.transaction.support.TransactionTemplate;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.*;

import static org.assertj.core.api.Assertions.*;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@EnabledIfEnvironmentVariable(named = "FLASH_SALE_TEST_JDBC_URL", matches = "jdbc:mariadb://127[.]0[.]0[.]1:[0-9]+/flash_sale_qa")
@SpringBootTest(properties = "spring.datasource.url=${FLASH_SALE_TEST_JDBC_URL}")
@AutoConfigureMockMvc
class FlashSaleDatabaseTest {
    @Autowired JdbcTemplate db;
    @Autowired FlashSaleService sales;
    @Autowired CartService carts;
    @Autowired TransactionTemplate tx;
    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    private long variant;
    private final String key = UUID.randomUUID().toString();
    private final LocalDateTime start = LocalDateTime.now().minusMinutes(1);
    private final LocalDateTime end = start.plusHours(1);

    @BeforeEach void catalog() {
        db.update("insert into brands(name,slug) values(?,?)", key,key);
        db.update("insert into categories(name,slug) values(?,?)", key,key);
        db.update("""
            insert into products(name,slug,category_id,brand_id,shelf_life_days,status,created_at,updated_at)
            select ?,?,c.id,b.id,30,'ACTIVE',now(),now() from categories c, brands b where c.slug=? and b.slug=?
            """, key,key,key,key);
        db.update("""
            insert into product_variants(product_id,sku,name,price,stock_quantity,weight_gram,is_active)
            select id,?,'QA',100,3,50,true from products where slug=?
            """,key,key);
        variant = db.queryForObject("select id from product_variants where sku=?", Long.class, key);
    }

    private FlashSaleRequest.Item item(long id, int limit) {
        return new FlashSaleRequest.Item(id, BigDecimal.TEN, BigDecimal.valueOf(limit));
    }
    private FlashSaleRequest request(LocalDateTime from, LocalDateTime until, int limit) {
        return new FlashSaleRequest(key, from, until, List.of(item(variant, limit)));
    }
    private FlashSaleResponse create(int limit) { return sales.create(request(start, end, limit)); }

    private CartResponse addToCart(long sku, Long saleId, int quantity) {
        var request = new CartItemRequest();
        request.setGuestSessionId(key);
        request.setVariantId(sku);
        request.setSaleId(saleId);
        request.setQuantity(quantity);
        return carts.addItem(null, request);
    }

    private CartResponse updateCart(int quantity) {
        var request = new UpdateCartItemRequest();
        request.setGuestSessionId(key);
        request.setQuantity(quantity);
        return carts.updateItemQuantity(null, variant, request);
    }

    @Test void cartHttpUsesServerPriceAndKeepsRegularSiblingAtCatalogPrice() throws Exception {
        long saleId = create(2).id();
        mvc.perform(post("/api/v1/cart/items").contentType(MediaType.APPLICATION_JSON).content("""
                {"guestSessionId":"%s","saleId":%d,"variantId":%d,"quantity":2,"unitPrice":1}
                """.formatted(key, saleId, variant)))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.items[0].unitPrice").value(10))
                .andExpect(jsonPath("$.data.items[0].lineTotal").value(20))
                .andExpect(jsonPath("$.data.subtotal").value(20));
        db.update("""
                insert into product_variants(product_id,sku,name,price,stock_quantity,weight_gram,is_active)
                select product_id,?,'other',75,5,80,true from product_variants where id=?
                """, key + "-other", variant);
        long sibling = db.queryForObject("select id from product_variants where sku=?", Long.class, key + "-other");
        assertThatThrownBy(() -> addToCart(sibling, saleId, 1)).isInstanceOf(BadRequestException.class);
        addToCart(sibling, null, 2);
        var reloaded = carts.getCart(null, key);
        assertThat(reloaded.getSubtotal()).isEqualByComparingTo("170");
        assertThat(reloaded.getItems()).filteredOn(i -> i.getVariantId().equals(sibling)).singleElement()
                .satisfies(i -> assertThat(i.getUnitPrice()).isEqualByComparingTo("75"));
        assertThat(sales.get(saleId).items().getFirst().soldQuantity()).isZero();
    }

    @Test void cartRejectsExcessIncludingExistingUnitsAndNeverReservesQuota() {
        long saleId = create(2).id();
        addToCart(variant, saleId, 1);
        assertThatThrownBy(() -> addToCart(variant, saleId, 2)).hasMessageContaining("2 suất");
        assertThatThrownBy(() -> updateCart(3)).hasMessageContaining("2 suất");
        assertThat(carts.getCart(null, key).getTotalQuantity()).isOne();
        assertThat(updateCart(2).getSubtotal()).isEqualByComparingTo("20");
        assertThat(sales.get(saleId).items().getFirst().soldQuantity()).isZero();
        tx.executeWithoutResult(t -> sales.claimForCheckout(saleId, variant, 1));
        assertThat(carts.getCart(null, key).getSubtotal()).isEqualByComparingTo("200");
        assertThat(updateCart(1).getSubtotal()).isEqualByComparingTo("10");
        tx.executeWithoutResult(t -> sales.claimForCheckout(saleId, variant, 1));
        assertThat(carts.getCart(null, key).getSubtotal()).isEqualByComparingTo("100");
        assertThatThrownBy(() -> addToCart(variant, saleId, 1)).isInstanceOf(BadRequestException.class);
    }

    @Test void cartRepricesAfterCancellationExpiryAndStockChanges() {
        long saleId = create(2).id();
        addToCart(variant, saleId, 2);
        sales.cancel(saleId);
        assertThat(carts.getCart(null, key).getSubtotal()).isEqualByComparingTo("200");
        assertThatThrownBy(() -> addToCart(variant, saleId, 1)).isInstanceOf(BadRequestException.class);
        sales.reactivate(saleId);
        assertThat(carts.getCart(null, key).getSubtotal()).isEqualByComparingTo("20");
        db.update("update product_variants set stock_quantity=1 where id=?", variant);
        assertThat(carts.getCart(null, key).getSubtotal()).isEqualByComparingTo("200");
        db.update("update product_variants set stock_quantity=3 where id=?", variant);
        db.update("update flash_sales set start_time=?,end_time=? where id=?", start.minusDays(1),end.minusDays(1),saleId);
        assertThat(carts.getCart(null, key).getSubtotal()).isEqualByComparingTo("200");
        assertThatThrownBy(() -> addToCart(variant, saleId, 1)).isInstanceOf(BadRequestException.class);
        assertThat(sales.get(saleId).items().getFirst().soldQuantity()).isZero();
    }

    @Test void cartRegularAddUpdateRemoveAndClearStillUseCatalogPrice() {
        assertThat(addToCart(variant, null, 1).getSubtotal()).isEqualByComparingTo("100");
        assertThat(updateCart(3).getSubtotal()).isEqualByComparingTo("300");
        assertThatThrownBy(() -> updateCart(4)).isInstanceOf(BadRequestException.class);
        assertThat(carts.removeItem(null, variant, key).getItems()).isEmpty();
        addToCart(variant, null, 1);
        assertThat(carts.clearCart(null, key).getSubtotal()).isEqualByComparingTo("0");
    }

    @Test void cartMergeRequotesCombinedQuantityAndPreservesUnits() {
        long saleId = create(2).id();
        db.update("insert into accounts(email,password_hash,role,status,created_at) values(?,?,'CUSTOMER','ACTIVE',now())",
                key + "@example.test", "unused-test-hash");
        long accountId = db.queryForObject("select id from accounts where email=?", Long.class, key + "@example.test");
        db.update("insert into users(account_id,full_name) values(?,?)", accountId, "QA");
        var request = new CartItemRequest();
        request.setVariantId(variant);
        request.setQuantity(1);
        assertThat(carts.addItem(accountId, request).getSubtotal()).isEqualByComparingTo("10");
        addToCart(variant, saleId, 2);
        assertThat(carts.mergeGuestCart(accountId, key).getTotalQuantity()).isEqualTo(3);
        assertThat(carts.getCart(accountId, null).getSubtotal()).isEqualByComparingTo("300");
        assertThat(sales.get(saleId).items().getFirst().soldQuantity()).isZero();
    }

    @Test void readsDoNotSellAndUnavailableItemsDisappear() {
        var s = create(2);
        assertThat(sales.activeItems(s.id()).getFirst().regularPrice()).isEqualByComparingTo("100");
        assertThat(sales.active()).extracting(FlashSaleResponse::id).contains(s.id());
        assertThat(sales.get(s.id()).items().getFirst().soldQuantity()).isZero();
        db.update("update product_variants set price=5 where id=?",variant);
        assertThat(sales.activeItems(s.id())).isEmpty();
        db.update("update product_variants set price=100,stock_quantity=0 where id=?",variant);
        assertThat(sales.activeItems(s.id())).isEmpty();
        db.update("update product_variants set stock_quantity=3,is_active=false where id=?",variant);
        assertThat(sales.activeItems(s.id())).isEmpty();
        sales.cancel(s.id());
        assertThat(sales.active()).extracting(FlashSaleResponse::id).doesNotContain(s.id());
        assertThatThrownBy(() -> sales.activeItems(s.id())).isInstanceOf(ResourceNotFoundException.class);
    }

    @Test void overlappingVariantRejectedAndTouchingWindowsAllowed() {
        var first = create(1);
        assertThatThrownBy(() -> create(2)).isInstanceOfSatisfying(AppException.class,
                e -> assertThat(e.getStatus().value()).isEqualTo(409));
        var later = sales.create(request(end, end.plusHours(1), 2));
        assertThat(sales.active()).extracting(FlashSaleResponse::id).doesNotContain(later.id());
        sales.cancel(first.id());
        assertThat(create(1).items()).hasSize(1);
    }

    @Test void editsPreserveCountersAndRejectInvalidLimits() {
        var s = create(3);
        tx.executeWithoutResult(t -> sales.claimForCheckout(s.id(), variant, 2));
        assertThatThrownBy(() -> sales.update(s.id(), request(start,end,1))).isInstanceOf(BadRequestException.class);
        assertThatThrownBy(() -> sales.update(s.id(), request(start,end,6))).isInstanceOf(BadRequestException.class);
        var item = sales.update(s.id(), request(start,end,2)).items().getFirst();
        assertThat(item.soldQuantity()).isEqualTo(2);
        assertThat(sales.activeItems(s.id())).isEmpty();
    }

    @Test void rollbackAndTransactionRequirement() {
        var s = create(1);
        assertThatThrownBy(() -> sales.claimForCheckout(s.id(), variant, 1)).isInstanceOf(IllegalTransactionStateException.class);
        tx.executeWithoutResult(t -> {
            assertThat(sales.claimForCheckout(s.id(), variant, 1)).isEqualByComparingTo("10");
            t.setRollbackOnly();
        });
        assertThat(sales.get(s.id()).items().getFirst().soldQuantity()).isZero();
        sales.cancel(s.id());
        assertThatThrownBy(() -> tx.executeWithoutResult(t -> sales.claimForCheckout(s.id(), variant, 1)))
                .isInstanceOf(BadRequestException.class);
    }

    @Test void concurrentSchedulingOfSameVariant() throws Exception {
        assertOneSuccess(() -> { create(1); return true; });
    }

    @Test void adminAndStorefrontApiRoundTrip() throws Exception {
        var auth = user("manager").roles("ADMIN");
        String path = "/api/v1/admin/flash-sales";
        String result = mvc.perform(post(path).with(auth).contentType(MediaType.APPLICATION_JSON)
                        .content(json.writeValueAsBytes(request(start,end,2))))
                .andExpect(status().isCreated()).andExpect(jsonPath("$.data.status").value("ACTIVE"))
                .andReturn().getResponse().getContentAsString();
        long id = json.readTree(result).at("/data/id").asLong();
        String publicItems = "/api/v1/flash-sales/" + id + "/items";
        mvc.perform(get(publicItems)).andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].variantId").value(variant))
                .andExpect(jsonPath("$.data[0].flashSalePrice").value(10.0))
                .andExpect(jsonPath("$.data[0].regularPrice").value(100.0))
                .andExpect(jsonPath("$.data[0].remaining").value(2));
        mvc.perform(put(path + "/" + id).with(auth).contentType(MediaType.APPLICATION_JSON)
                        .content(json.writeValueAsBytes(request(start,end,3))))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.items[0].remaining").value(3));
        mvc.perform(delete(path + "/" + id).with(auth)).andExpect(status().isOk());
        mvc.perform(get(publicItems)).andExpect(status().isNotFound());
        var edited = new FlashSaleRequest(key + " edited", start, end,
                List.of(new FlashSaleRequest.Item(variant, BigDecimal.ONE, BigDecimal.valueOf(2))));
        mvc.perform(put(path + "/" + id).with(auth).contentType(MediaType.APPLICATION_JSON)
                        .content(json.writeValueAsBytes(edited)))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.status").value("CANCELLED"));
        assertThat(sales.active()).extracting(FlashSaleResponse::id).doesNotContain(id);
        mvc.perform(post(path + "/" + id + "/reactivate").with(auth))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data.status").value("ACTIVE"));
        assertThat(sales.active()).extracting(FlashSaleResponse::id).contains(id);
        mvc.perform(get(publicItems)).andExpect(status().isOk())
                .andExpect(jsonPath("$.data[0].flashSalePrice").value(1.0))
                .andExpect(jsonPath("$.data[0].remaining").value(2));
    }

    @Test void expiredCancelledSaleNeedsNewDatesAndFutureSaleStaysHidden() {
        long id = create(1).id();
        sales.cancel(id);
        sales.update(id, request(start.minusDays(1), end.minusDays(1), 1));
        assertThatThrownBy(() -> sales.reactivate(id)).isInstanceOf(BadRequestException.class).hasMessageContaining("hết hạn");
        assertThat(sales.get(id).status()).isEqualTo(FlashSaleStatus.CANCELLED);
        sales.update(id, request(start.plusDays(1), end.plusDays(1), 1));
        assertThat(sales.reactivate(id).status()).isEqualTo(FlashSaleStatus.UPCOMING);
        assertThat(sales.active()).extracting(FlashSaleResponse::id).doesNotContain(id);
    }

    @Test void editingCancelledSaleDoesNotReserveVariantButReactivationChecksOverlap() {
        long id = create(2).id();
        sales.cancel(id);
        long other = create(1).id();
        assertThat(sales.update(id, request(start, end, 3)).status()).isEqualTo(FlashSaleStatus.CANCELLED);
        assertThatThrownBy(() -> sales.reactivate(id)).isInstanceOfSatisfying(AppException.class,
                ex -> assertThat(ex.getStatus().value()).isEqualTo(409));
        assertThat(sales.get(id).status()).isEqualTo(FlashSaleStatus.CANCELLED);
        assertThat(sales.get(other).status()).isEqualTo(FlashSaleStatus.ACTIVE);
    }

    @Test void reactivationChecksCurrentPriceStockAndSellability() {
        long id = create(2).id();
        sales.cancel(id);
        db.update("update product_variants set price=10 where id=?", variant);
        assertThatThrownBy(() -> sales.reactivate(id)).hasMessageContaining("Giá Flash Sale");
        db.update("update product_variants set price=100,stock_quantity=1 where id=?", variant);
        assertThatThrownBy(() -> sales.reactivate(id)).hasMessageContaining("tồn kho");
        db.update("update product_variants set stock_quantity=2,is_active=false where id=?", variant);
        assertThatThrownBy(() -> sales.reactivate(id)).hasMessageContaining("ngừng bán");
        assertThat(sales.get(id).status()).isEqualTo(FlashSaleStatus.CANCELLED);
    }

    @Test void editsAndReactivationPreserveSoldUnitsAndRequireRemainingQuota() {
        long id = create(2).id();
        tx.executeWithoutResult(t -> sales.claimForCheckout(id, variant, 2));
        sales.cancel(id);
        assertThatThrownBy(() -> sales.update(id, request(start, end, 1))).hasMessageContaining("số đã bán");
        assertThatThrownBy(() -> sales.reactivate(id)).hasMessageContaining("hết suất");
        assertThat(sales.update(id, request(start, end, 3)).items().getFirst().soldQuantity()).isEqualTo(2);
        var item = sales.reactivate(id).items().getFirst();
        assertThat(item.soldQuantity()).isEqualTo(2);
        assertThat(item.remaining()).isOne();
        assertThatThrownBy(() -> sales.reactivate(id)).isInstanceOf(BadRequestException.class);
    }

    @Test void concurrentReactivationsCannotPublishOverlappingSales() throws Exception {
        long first = create(1).id();
        sales.cancel(first);
        long second = create(1).id();
        sales.cancel(second);
        var ids = new ConcurrentLinkedQueue<>(List.of(first, second));
        assertOneSuccess(() -> { sales.reactivate(ids.remove()); return true; });
        assertThat(List.of(sales.get(first).status(), sales.get(second).status()))
                .containsExactlyInAnyOrder(FlashSaleStatus.ACTIVE, FlashSaleStatus.CANCELLED);
    }

    @Test void distinctVariantsOfSameProductAndSoldItemHistory() {
        String otherSku = key + "-2";
        db.update("""
            insert into product_variants(product_id,sku,name,price,stock_quantity,weight_gram,is_active)
            select product_id,?,'QA2',150,3,75,true from product_variants where id=?
            """,otherSku,variant);
        long other = db.queryForObject("select id from product_variants where sku=?", Long.class, otherSku);
        var s = sales.create(new FlashSaleRequest(key,start,end,List.of(item(variant,2),item(other,1))));
        assertThat(s.items()).hasSize(2);
        tx.executeWithoutResult(t -> sales.claimForCheckout(s.id(), variant, 1));
        assertThatThrownBy(() -> sales.update(s.id(), new FlashSaleRequest(key,start,end,List.of(item(other,1)))))
                .isInstanceOf(BadRequestException.class);
        assertThat(sales.update(s.id(), request(start,end,2)).items()).hasSize(1);
        assertThat(sales.activeItems(s.id()).getFirst().remaining()).isOne();
    }

    @Test void concurrentOrdersCompeteForLastUnit() throws Exception {
        var s = create(1);
        assertOneSuccess(() -> { tx.executeWithoutResult(t -> sales.claimForCheckout(s.id(), variant, 1)); return true; });
        assertThat(sales.get(s.id()).items().getFirst().soldQuantity()).isOne();
    }

    private void assertOneSuccess(Callable<Boolean> work) throws Exception {
        var gate = new CyclicBarrier(2);
        Callable<Boolean> task = () -> {
            gate.await(10, TimeUnit.SECONDS);
            try { return work.call(); }
            catch (AppException e) {
                assertThat(e.getStatus().value()).isIn(400, 409);
                return false;
            }
        };
        try (var pool = Executors.newFixedThreadPool(2)) {
            var results = pool.invokeAll(List.of(task,task), 20, TimeUnit.SECONDS);
            assertThat(List.of(results.get(0).get(),results.get(1).get())).containsExactlyInAnyOrder(true,false);
        }
    }
}
