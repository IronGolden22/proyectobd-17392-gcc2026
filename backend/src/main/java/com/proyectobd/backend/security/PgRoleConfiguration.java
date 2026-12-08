package com.proyectobd.backend.security;

import org.aopalliance.intercept.MethodInterceptor;
import org.springframework.aop.Advisor;
import org.springframework.aop.support.DefaultPointcutAdvisor;
import org.springframework.aop.support.StaticMethodMatcherPointcut;
import org.springframework.beans.factory.ObjectProvider;
import org.springframework.beans.factory.config.BeanDefinition;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.context.annotation.Role;
import org.springframework.core.Ordered;
import org.springframework.core.annotation.AnnotatedElementUtils;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.transaction.annotation.EnableTransactionManagement;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionSynchronizationManager;

import java.lang.reflect.Method;

/**
 * Configuracion transaccional que aplica SET LOCAL ROLE <rol_pg> en cada
 * transaccion activa segun la identidad del usuario autenticado.
 */
@Configuration
@Role(BeanDefinition.ROLE_INFRASTRUCTURE)
@EnableTransactionManagement(order = 0)
public class PgRoleConfiguration {

    @Bean
    @Role(BeanDefinition.ROLE_INFRASTRUCTURE)
    public static Advisor pgRoleTransactionAdvisor(ObjectProvider<JdbcTemplate> jdbcTemplateProvider) {
        StaticMethodMatcherPointcut pointcut = new StaticMethodMatcherPointcut() {
            @Override
            public boolean matches(Method method, Class<?> targetClass) {
                return targetClass.getPackageName().startsWith("com.proyectobd.backend")
                        && (AnnotatedElementUtils.hasAnnotation(targetClass, Transactional.class)
                        || AnnotatedElementUtils.hasAnnotation(method, Transactional.class));
            }
        };

        MethodInterceptor interceptor = invocation -> {
            String pgRole = AuthContextHolder.effectivePgRole();
            if (pgRole != null && TransactionSynchronizationManager.isActualTransactionActive()) {
                JdbcTemplate jdbc = jdbcTemplateProvider.getIfAvailable();
                if (jdbc != null) {
                    jdbc.execute("SET LOCAL ROLE " + pgRole);
                }
            }
            return invocation.proceed();
        };

        DefaultPointcutAdvisor advisor = new DefaultPointcutAdvisor(pointcut, interceptor);
        advisor.setOrder(Ordered.LOWEST_PRECEDENCE);
        return advisor;
    }
}
