package com.sweetlab.backend;

import com.fasterxml.jackson.databind.ObjectMapper;
import com.sweetlab.backend.security.CustomUserDetailsService;
import com.sweetlab.backend.security.JwtService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.boot.test.autoconfigure.web.servlet.MockMvcPrint;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import com.sweetlab.backend.service.MediaService;

import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.*;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@EnabledIfEnvironmentVariable(named = "REVIEW_TEST_JDBC_URL", matches = "jdbc:mariadb://127[.]0[.]0[.]1:[0-9]+/review_qa")
@SpringBootTest(properties = "spring.datasource.url=${REVIEW_TEST_JDBC_URL}")
@AutoConfigureMockMvc(print = MockMvcPrint.NONE)
class ReviewDatabaseTest {
    @Autowired JdbcTemplate db;
    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;
    @Autowired JwtService jwt;
    @Autowired CustomUserDetailsService users;
    @MockitoBean MediaService media;
    private final String key = UUID.randomUUID().toString();
    private long product, variant, buyer;
    private String token;

    @BeforeEach void setup() {
        db.update("insert into brands(name,slug) values(?,?)", key, key);
        db.update("insert into categories(name,slug) values(?,?)", key, key);
        db.update("""
                insert into products(name,slug,category_id,brand_id,shelf_life_days,status,created_at,updated_at)
                select ?,?,c.id,b.id,30,'ACTIVE',now(),now() from categories c,brands b where c.slug=? and b.slug=?
                """, key,key,key,key);
        product = db.queryForObject("select id from products where slug=?", Long.class, key);
        db.update("""
                insert into product_variants(product_id,sku,name,price,stock_quantity,weight_gram,is_active)
                values(?,?,'QA',100,3,50,true)
                """, product,key);
        variant = db.queryForObject("select id from product_variants where sku=?", Long.class, key);
        buyer = profile(key, "CUSTOMER");
        token = bearer(key);
    }

    private long profile(String name, String role) {
        String email = name + "@example.test";
        db.update("insert into accounts(email,password_hash,role,status,created_at) values(?,'test',?,'ACTIVE',now())",email,role);
        db.update("insert into users(account_id,full_name) select id,? from accounts where email=?",name,email);
        return db.queryForObject("select id from users where full_name=?", Long.class, name);
    }

    private String bearer(String name) {
        return "Bearer " + jwt.generateToken(users.loadUserByUsername(name + "@example.test"));
    }

    private long order(long owner, String status, boolean containsProduct) {
        String code = UUID.randomUUID().toString();
        db.update("""
                insert into orders(user_id,order_code,status,shipping_recipient_name,shipping_phone,shipping_address,
                                   shipping_fee,discount_amount,created_at,updated_at)
                values(?,?,?,'QA','000','QA',0,0,now(),now())
                """,owner,code,status);
        long id = db.queryForObject("select id from orders where order_code=?",Long.class,code);
        if (containsProduct) db.update("""
                insert into order_items(order_id,product_variant_id,product_name,variant_name,unit_price,quantity)
                values(?,?,'QA','QA',100,1)
                """,id,variant);
        return id;
    }

    private String path() { return "/api/v1/products/" + product + "/reviews"; }
    private static final String ADMIN = "/api/v1/admin/reviews";

    private String adminToken() {
        profile(key + "-admin", "ADMIN");
        return bearer(key + "-admin");
    }

    private String detailPath(long orderId) {
        return ADMIN + "/" + orderId + "/" + product;
    }

    private ResultActions setStatus(String admin, long orderId, String status) throws Exception {
        return mvc.perform(patch(detailPath(orderId) + "/status").header("Authorization", admin)
                .contentType("application/json").content(json.writeValueAsBytes(Map.of("status", status))));
    }

    private void assertPublicSummary(int count, double average) throws Exception {
        for (String url : List.of("/api/v1/products/" + product, "/api/v1/products/slug/" + key)) {
            mvc.perform(get(url)).andExpect(status().isOk()).andExpect(jsonPath("$.data.reviewCount").value(count))
                    .andExpect(jsonPath("$.data.averageRating").value(average));
        }
        mvc.perform(get("/api/v1/products").param("keyword", key)).andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content[0].reviewCount").value(count))
                .andExpect(jsonPath("$.data.content[0].averageRating").value(average));
        Long categoryId = db.queryForObject("select category_id from products where id=?", Long.class, product);
        mvc.perform(get("/api/v1/recommendations").param("categoryId", categoryId.toString()).param("limit", "24"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.data[0].id").value(product))
                .andExpect(jsonPath("$.data[0].reviewCount").value(count))
                .andExpect(jsonPath("$.data[0].averageRating").value(average));
    }

    @Test void moderationPersistsAndUpdatesEveryPublicSummary() throws Exception {
        String admin = adminToken();
        long low = order(buyer, "DELIVERED", true);
        long high = order(buyer, "DELIVERED", true);
        submit(low, 1, "Nhận xét ban đầu").andExpect(status().isCreated());
        submit(high, 5, "Ngon").andExpect(status().isCreated());
        assertPublicSummary(2, 3.0);
        mvc.perform(get(detailPath(low)).header("Authorization", admin))
                .andExpect(jsonPath("$.data.status").value("VISIBLE"));
        for (int i = 0; i < 2; i++) {
            setStatus(admin, low, "HIDDEN").andExpect(status().isOk())
                    .andExpect(jsonPath("$.data.status").value("HIDDEN"));
        }
        mvc.perform(get(path())).andExpect(jsonPath("$.data.length()").value(1))
                .andExpect(jsonPath("$.data[0].orderId").value(high));
        assertPublicSummary(1, 5.0);
        mvc.perform(get("/api/v1/reviews/purchases").param("productId", "" + product).header("Authorization", token))
                .andExpect(jsonPath("$.data[1].orderId").value(low)).andExpect(jsonPath("$.data[1].reviewed").value(true));
        submit(low, 4, "Gửi lại").andExpect(status().isConflict());
        Long total = db.queryForObject("select count(*) from reviews", Long.class);
        Long hidden = db.queryForObject("select count(*) from reviews where moderation_status='HIDDEN'", Long.class);
        Double mean = db.queryForObject("select avg(rating) from reviews", Double.class);
        mvc.perform(get(ADMIN + "/statistics").header("Authorization", admin)).andExpect(status().isOk())
                .andExpect(jsonPath("$.data.total").value(total.intValue()))
                .andExpect(jsonPath("$.data.visible").value(total.intValue() - hidden.intValue()))
                .andExpect(jsonPath("$.data.hidden").value(hidden.intValue()))
                .andExpect(jsonPath("$.data.averageRating", org.hamcrest.Matchers.closeTo(mean, 0.0001)));
        setStatus(admin, high, "HIDDEN").andExpect(status().isOk());
        assertPublicSummary(0, 0.0);
        setStatus(admin, high, "VISIBLE").andExpect(status().isOk());
        setStatus(admin, low, "VISIBLE").andExpect(status().isOk())
                .andExpect(jsonPath("$.data.rating").value(1)).andExpect(jsonPath("$.data.comment").value("Nhận xét ban đầu"));
        mvc.perform(get(path())).andExpect(jsonPath("$.data.length()").value(2));
        assertPublicSummary(2, 3.0);
        verifyNoInteractions(media);
    }

    @Test void adminSearchFiltersSortsAndPagesWithoutDuplicatingProductImages() throws Exception {
        String admin = adminToken();
        long early = order(buyer, "DELIVERED", true);
        long late = order(buyer, "DELIVERED", true);
        submit(early, 5, "Comment-" + key).andExpect(status().isCreated());
        submit(late, 2, "").andExpect(status().isCreated());
        db.update("update users set full_name=? where id=?", "Buyer-" + key, buyer);
        db.update("update products set name=? where id=?", "Product-" + key, product);
        db.update("update reviews set created_at='2020-01-01' where order_id=? and product_id=?", early, product);
        db.update("insert into product_images(product_id,image_url,display_order,is_thumbnail) values(?, ?, 0, false), (?, ?, 1, true)",
                product, "/first.png", product, "/thumb.png");
        String code = db.queryForObject("select order_code from orders where id=?", String.class, early);
        setStatus(admin, early, "HIDDEN").andExpect(status().isOk());
        mvc.perform(get(detailPath(early)).header("Authorization", admin)).andExpect(status().isOk())
                .andExpect(jsonPath("$.data.productName").value("Product-" + key))
                .andExpect(jsonPath("$.data.thumbnailUrl").value("/thumb.png"))
                .andExpect(jsonPath("$.data.customerName").value("Buyer-" + key))
                .andExpect(jsonPath("$.data.orderCode").value(code)).andExpect(jsonPath("$.data.createdAt").exists())
                .andExpect(jsonPath("$.data.email").doesNotHaveJsonPath()).andExpect(jsonPath("$.data.phone").doesNotHaveJsonPath());
        for (String keyword : List.of("product-" + key, "buyer-" + key, code, "comment-" + key)) {
            mvc.perform(get(ADMIN).header("Authorization", admin).param("keyword", keyword)
                            .param("rating", "5").param("status", "HIDDEN"))
                    .andExpect(status().isOk()).andExpect(jsonPath("$.data.totalElements").value(1))
                    .andExpect(jsonPath("$.data.content[0].orderId").value(early));
        }
        for (String sort : List.of("oldest", "newest", "rating_desc", "rating_asc")) {
            boolean earlyFirst = sort.equals("oldest") || sort.equals("rating_desc");
            for (int page = 0; page < 2; page++) {
                mvc.perform(get(ADMIN).header("Authorization", admin).param("keyword", key).param("sort", sort)
                                .param("size", "1").param("page", "" + page))
                        .andExpect(status().isOk()).andExpect(jsonPath("$.data.totalPages").value(2))
                        .andExpect(jsonPath("$.data.content[0].orderId").value((page == 0) == earlyFirst ? early : late));
            }
        }
        for (var mismatch : List.of(Map.of("rating", "1"), Map.of("status", "VISIBLE", "rating", "5"))) {
            var query = get(ADMIN).header("Authorization", admin).param("keyword", key);
            mismatch.forEach(query::param);
            mvc.perform(query).andExpect(jsonPath("$.data.totalElements").value(0));
        }
    }

    @Test void guestAndCustomerCannotUseAnyModerationEndpoint() throws Exception {
        long id = order(buyer, "DELIVERED", true);
        for (boolean signedIn : List.of(false, true)) {
            for (var req : List.of(get(ADMIN), get(ADMIN + "/statistics"), get(detailPath(id)),
                    patch(detailPath(id) + "/status").contentType("application/json").content("{\"status\":\"HIDDEN\"}"))) {
                if (signedIn) req.header("Authorization", token);
                mvc.perform(req).andExpect(signedIn ? status().isForbidden() : status().isUnauthorized());
            }
        }
    }

    @Test void adminRejectsInvalidQueriesAndOnlyAllowsStatusChanges() throws Exception {
        String admin = adminToken();
        long id = order(buyer, "DELIVERED", true);
        submit(id, 1, key).andExpect(status().isCreated());
        for (var entry : Map.of("rating", "6", "status", "OTHER", "size", "101", "page", "-1", "sort", "comment").entrySet()) {
            mvc.perform(get(ADMIN).header("Authorization", admin).param(entry.getKey(), entry.getValue())).andExpect(status().isBadRequest());
        }
        for (String body : List.of("{}", "{\"status\":0}", "{\"status\":\"OTHER\"}",
                "{\"status\":\"HIDDEN\",\"rating\":5,\"comment\":\"edited\"}")) {
            mvc.perform(patch(detailPath(id) + "/status").header("Authorization", admin).contentType("application/json")
                    .content(body)).andExpect(status().isBadRequest());
        }
        mvc.perform(get(detailPath(id)).header("Authorization", admin)).andExpect(jsonPath("$.data.status").value("VISIBLE"))
                .andExpect(jsonPath("$.data.rating").value(1)).andExpect(jsonPath("$.data.comment").value(key));
        mvc.perform(get(detailPath(Long.MAX_VALUE)).header("Authorization", admin)).andExpect(status().isNotFound());
        setStatus(admin, Long.MAX_VALUE, "HIDDEN").andExpect(status().isNotFound());
    }
    private ResultActions submit(long orderId, Number rating, String comment) throws Exception {
        return mvc.perform(post(path()).header("Authorization",token).contentType("application/json")
                .content(json.writeValueAsBytes(Map.of("orderId",orderId,"rating",rating,"comment",comment,
                        "userId",999999L))));
    }

    @Test void guestCanReadButCannotSubmitOrSeePurchaseHistory() throws Exception {
        mvc.perform(get(path())).andExpect(status().isOk()).andExpect(jsonPath("$.data").isEmpty());
        mvc.perform(post(path()).contentType("application/json").content("{}")).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/v1/reviews/purchases").param("productId", ""+product)).andExpect(status().isUnauthorized());
    }

    @Test void adminCannotWriteCustomerReviews() throws Exception {
        profile(key+"-admin","ADMIN");
        token = bearer(key+"-admin");
        submit(order(buyer,"DELIVERED",true),5,"QA").andExpect(status().isForbidden());
        mvc.perform(get("/api/v1/reviews/purchases").header("Authorization",token)
                .param("productId",""+product)).andExpect(status().isForbidden());
    }

    @Test void deliveredOrderMustContainThisProduct() throws Exception {
        submit(order(buyer,"DELIVERED",false),5,"QA").andExpect(status().isForbidden());
    }

    @ParameterizedTest @ValueSource(strings = {"PENDING","CONFIRMED","SHIPPING","CANCELLED","RETURNED"})
    void deliveryIsRequired(String status) throws Exception {
        submit(order(buyer,status,true),5,"QA").andExpect(status().isForbidden());
    }

    @Test void anotherCustomersOrderIsNeitherVisibleNorReviewable() throws Exception {
        long foreign = order(profile(key+"-other","CUSTOMER"),"DELIVERED",true);
        submit(foreign,5,"QA").andExpect(status().isForbidden());
        mvc.perform(get("/api/v1/reviews/purchases").header("Authorization",token)
                .param("productId",""+product)).andExpect(status().isOk()).andExpect(jsonPath("$.data").isEmpty());
    }

    @ParameterizedTest @ValueSource(doubles = {0,6,2.5})
    void invalidRatingRejected(double rating) throws Exception {
        submit(order(buyer,"DELIVERED",true),rating,"QA").andExpect(status().isBadRequest());
    }

    @Test void commentMustFitMariaDbTextInUtf8Bytes() throws Exception {
        submit(order(buyer,"DELIVERED",true),4,"ế".repeat(21846)).andExpect(status().isBadRequest());
    }

    @Test void persistsUnderJwtOwnerAndUpdatesCatalogAggregates() throws Exception {
        long first = order(buyer,"DELIVERED",true);
        submit(first,1,"  Đã dùng  ").andExpect(status().isCreated()).andExpect(jsonPath("$.data.userId").value(buyer))
                .andExpect(jsonPath("$.data.rating").value(1)).andExpect(jsonPath("$.data.comment").value("Đã dùng"))
                .andExpect(jsonPath("$.data.verifiedPurchase").value(true)).andExpect(jsonPath("$.data.createdAt").exists())
                .andExpect(jsonPath("$.data.images").doesNotHaveJsonPath());
        submit(first,4,"overwrite").andExpect(status().isConflict());
        submit(order(buyer,"DELIVERED",true),5," ").andExpect(status().isCreated());
        mvc.perform(get(path())).andExpect(jsonPath("$.data.length()").value(2))
                .andExpect(jsonPath("$.data[1].verifiedPurchase").value(true))
                .andExpect(jsonPath("$.data[1].images").doesNotHaveJsonPath());
        verifyNoInteractions(media);
        mvc.perform(get("/api/v1/reviews/purchases").header("Authorization",token).param("productId",""+product))
                .andExpect(jsonPath("$.data[0].reviewed").value(true)).andExpect(jsonPath("$.data[1].reviewed").value(true));
        mvc.perform(get("/api/v1/products/"+product)).andExpect(status().isOk())
                .andExpect(jsonPath("$.data.averageRating").value(3.0)).andExpect(jsonPath("$.data.reviewCount").value(2));
        mvc.perform(get("/api/v1/products").param("keyword",key)).andExpect(status().isOk())
                .andExpect(jsonPath("$.data.content[0].reviewCount").value(2))
                .andExpect(jsonPath("$.data.content[0].averageRating").value(3.0));
        assertThat(db.queryForObject("select rating from reviews where order_id=? and product_id=?",Integer.class,first,product)).isOne();
    }

    @Test void concurrentSubmissionsCreateOnlyOneRow() throws Exception {
        long id = order(buyer,"DELIVERED",true);
        var gate = new CyclicBarrier(2);
        Callable<Integer> send = () -> {
            gate.await(10,TimeUnit.SECONDS);
            return submit(id,5,"QA").andReturn().getResponse().getStatus();
        };
        try (var pool = Executors.newFixedThreadPool(2)) {
            var results = pool.invokeAll(List.of(send,send),20,TimeUnit.SECONDS);
            assertThat(List.of(results.get(0).get(),results.get(1).get())).containsExactlyInAnyOrder(201,409);
        }
        assertThat(db.queryForObject("select count(*) from reviews where order_id=?",Integer.class,id)).isOne();
    }

    @Test void rejectsMultipartWithoutCreatingReview() throws Exception {
        long id = order(buyer, "DELIVERED", true);
        byte[] review = json.writeValueAsBytes(Map.of("orderId", id, "rating", 5, "comment", "QA"));
        mvc.perform(multipart(path()).file(new MockMultipartFile(
                        "review", "review.json", "application/json", review)).header("Authorization", token))
                .andExpect(status().isUnsupportedMediaType());
        assertThat(db.queryForObject("select count(*) from reviews where order_id=?", Integer.class, id)).isZero();
        verifyNoInteractions(media);
    }

    @Test void historicalReviewWithoutMatchingPurchaseHasNoBadge() throws Exception {
        long id = order(buyer, "DELIVERED", false);
        db.update("insert into reviews(order_id,product_id,user_id,rating,created_at) values(?,?,?,4,now())", id, product, buyer);
        mvc.perform(get(path())).andExpect(jsonPath("$.data[0].verifiedPurchase").value(false))
                .andExpect(jsonPath("$.data[0].images").doesNotHaveJsonPath());
    }
}
