use actix_web::web;

use crate::api::handlers::{
    auth_handler, website_handler, domain_handler,
    page_handler, ticket_handler, analytics_handler,
};
use crate::api::middleware::auth::AuthMiddleware;
use crate::config::Config;

pub fn configure(cfg: &mut web::ServiceConfig, config: Config) {
    let auth = AuthMiddleware::new(config.clone());

    cfg
        // Auth routes (public)
        .service(
            web::scope("/auth")
                .route("/register", web::post().to(auth_handler::register))
                .route("/login", web::post().to(auth_handler::login))
                .route("/forgot-password", web::post().to(auth_handler::forgot_password))
                .service(
                    web::scope("")
                        .wrap(AuthMiddleware::new(config.clone()))
                        .route("/profile", web::get().to(auth_handler::get_profile))
                )
        )
        // Website routes (authenticated)
        .service(
            web::scope("/websites")
                .wrap(AuthMiddleware::new(config.clone()))
                .route("", web::get().to(website_handler::list))
                .route("", web::post().to(website_handler::create))
                .route("/{id}", web::get().to(website_handler::get))
                .route("/{id}", web::put().to(website_handler::update))
                .route("/{id}", web::delete().to(website_handler::delete))
        )
        // Domain routes (authenticated)
        .service(
            web::scope("/domains")
                .wrap(AuthMiddleware::new(config.clone()))
                .route("", web::get().to(domain_handler::list))
                .route("", web::post().to(domain_handler::create))
                .route("/{id}", web::put().to(domain_handler::update))
                .route("/{id}", web::delete().to(domain_handler::delete))
        )
        // CMS page routes (authenticated)
        .service(
            web::scope("/pages")
                .wrap(AuthMiddleware::new(config.clone()))
                .route("", web::get().to(page_handler::list))
                .route("", web::post().to(page_handler::create))
                .route("/{id}", web::get().to(page_handler::get))
                .route("/{id}", web::put().to(page_handler::update))
                .route("/{id}", web::delete().to(page_handler::delete))
        )
        // Support ticket routes (authenticated)
        .service(
            web::scope("/tickets")
                .wrap(AuthMiddleware::new(config.clone()))
                .route("", web::get().to(ticket_handler::list))
                .route("", web::post().to(ticket_handler::create))
                .route("/{id}", web::get().to(ticket_handler::get))
                .route("/{id}", web::put().to(ticket_handler::update))
        )
        // Analytics (authenticated)
        .service(
            web::scope("/analytics")
                .wrap(AuthMiddleware::new(config.clone()))
                .route("", web::get().to(analytics_handler::get_analytics))
        )
        // Security report (authenticated)
        .service(
            web::scope("/security-report")
                .wrap(AuthMiddleware::new(config.clone()))
                .route("", web::get().to(analytics_handler::get_security_report))
        )
        // Admin routes (authenticated + admin role enforced in handler)
        .service(
            web::scope("/admin")
                .wrap(AuthMiddleware::new(config.clone()))
                .route("/dashboard", web::get().to(analytics_handler::get_admin_dashboard))
        );

    let _ = auth;
}
