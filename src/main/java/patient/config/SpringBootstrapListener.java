package patient.config;

import org.springframework.boot.WebApplicationType;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.boot.autoconfigure.domain.EntityScan;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.context.ConfigurableApplicationContext;
import org.springframework.data.jpa.repository.config.EnableJpaRepositories;

import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import service.SpringContextHolder;

@SpringBootApplication(scanBasePackages = "patient")
@EnableJpaRepositories(basePackages = "patient.repository")
@EntityScan(basePackages = "patient.entity")
public class SpringBootstrapListener implements ServletContextListener {

    private ConfigurableApplicationContext springContext;

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        springContext = new SpringApplicationBuilder(SpringBootstrapListener.class)
                .web(WebApplicationType.NONE)
                .run();

        SpringContextHolder.setContext(springContext);
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        if (springContext != null) {
            springContext.close();
        }
    }
}