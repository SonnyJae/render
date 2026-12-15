package com.render.render;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

// 기동 확인용. 실제 DB에 접속하지 않도록 가짜 주소를 쓴다.
@SpringBootTest(properties = {
        "spring.datasource.url=jdbc:postgresql://127.0.0.1:1/test",
        "spring.datasource.username=test",
        "spring.datasource.password=test"
})
class RenderApplicationTests {

    @Test
    void contextLoads() {
    }

}
