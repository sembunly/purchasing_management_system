package com.bunlysem.purchasing.config;

import com.bunlysem.purchasing.modules.auth.security.DatabaseUserDetailsService;
import com.bunlysem.purchasing.modules.settings.service.NavigationService;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.authentication.dao.DaoAuthenticationProvider;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.method.configuration.EnableMethodSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.http.HttpMethod;

@Configuration
@EnableMethodSecurity
public class SecurityConfig {

    private final NavigationService navigationService;

    public SecurityConfig(NavigationService navigationService) {
        this.navigationService = navigationService;
    }

    @Bean
    SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http
            .authorizeHttpRequests(auth -> auth
                .requestMatchers("/css/**", "/js/**", "/fonts/**").permitAll()
                .requestMatchers("/auth/login", "/login", "/signup", "/access-denied").permitAll()
                .requestMatchers(HttpMethod.POST, "/requests/*/approve", "/requests/*/reject")
                    .hasAnyRole("ADMIN", "MANAGER")
                .anyRequest().authenticated())
            .exceptionHandling(errors -> errors.accessDeniedPage("/access-denied"))
            .formLogin(form -> form
                .loginPage("/auth/login")
                .loginProcessingUrl("/auth/login")
                .successHandler((request, response, authentication) ->
                    response.sendRedirect(request.getContextPath() + navigationService.groups(authentication).stream()
                        .flatMap(group -> group.items().stream())
                        .map(NavigationService.MenuItem::path)
                        .findFirst()
                        .orElse("/access-denied")))
                .failureUrl("/auth/login?error=true")
                .permitAll())
            .logout(logout -> logout
                .logoutUrl("/logout")
                .invalidateHttpSession(true)
                .clearAuthentication(true)
                .deleteCookies("JSESSIONID")
                .logoutSuccessUrl("/auth/login")
                .permitAll());
        return http.build();
    }

    @Bean
    PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    @Bean
    DaoAuthenticationProvider authenticationProvider(DatabaseUserDetailsService userDetailsService,
                                                       PasswordEncoder passwordEncoder) {
        DaoAuthenticationProvider provider = new DaoAuthenticationProvider(userDetailsService);
        provider.setPasswordEncoder(passwordEncoder);
        return provider;
    }
}
