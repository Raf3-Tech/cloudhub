mod api;
mod config;
mod errors;
mod models;
mod repositories;
mod services;

use actix_cors::Cors;
use actix_web::{middleware::Logger, web, App, HttpResponse, HttpServer};
use sqlx::postgres::PgPoolOptions;

use config::Config;
use repositories::{
    domain_repo::DomainRepository, page_repo::PageRepository, ticket_repo::TicketRepository,
    user_repo::UserRepository, website_repo::WebsiteRepository,
};
use services::{
    analytics_service::AnalyticsService, auth_service::AuthService, domain_service::DomainService,
    page_service::PageService, ticket_service::TicketService, website_service::WebsiteService,
};

#[actix_web::main]
async fn main() -> std::io::Result<()> {
    dotenv::dotenv().ok();
    env_logger::init();

    let config = Config::from_env();

    let pool = PgPoolOptions::new()
        .max_connections(10)
        .connect(&config.database_url)
        .await
        .expect("Failed to connect to database");

    sqlx::migrate!("./migrations")
        .run(&pool)
        .await
        .expect("Failed to run migrations");

    log::info!("Starting CloudHub API on {}:{}", config.host, config.port);

    let bind_addr = format!("{}:{}", config.host, config.port);
    let config_clone = config.clone();

    HttpServer::new(move || {
        let cors = Cors::default()
            .allow_any_origin()
            .allow_any_method()
            .allow_any_header()
            .max_age(3600);

        let auth_svc = web::Data::new(AuthService::new(
            UserRepository::new(pool.clone()),
            config_clone.clone(),
        ));
        let website_svc = web::Data::new(WebsiteService::new(WebsiteRepository::new(pool.clone())));
        let domain_svc = web::Data::new(DomainService::new(DomainRepository::new(pool.clone())));
        let page_svc = web::Data::new(PageService::new(PageRepository::new(pool.clone())));
        let ticket_svc = web::Data::new(TicketService::new(TicketRepository::new(pool.clone())));
        let analytics_svc = web::Data::new(AnalyticsService::new(
            UserRepository::new(pool.clone()),
            WebsiteRepository::new(pool.clone()),
            DomainRepository::new(pool.clone()),
            TicketRepository::new(pool.clone()),
        ));

        let cfg = config_clone.clone();
        App::new()
            .wrap(cors)
            .wrap(Logger::default())
            .app_data(auth_svc)
            .app_data(website_svc)
            .app_data(domain_svc)
            .app_data(page_svc)
            .app_data(ticket_svc)
            .app_data(analytics_svc)
            .app_data(web::JsonConfig::default().error_handler(|err, _| {
                let msg = err.to_string();
                actix_web::error::InternalError::from_response(
                    err,
                    HttpResponse::BadRequest().json(serde_json::json!({
                        "error": "bad_request",
                        "message": msg
                    })),
                )
                .into()
            }))
            .configure(|c| api::routes::configure(c, cfg))
            .route("/health", web::get().to(|| async {
                HttpResponse::Ok().json(serde_json::json!({ "status": "ok" }))
            }))
    })
    .bind(&bind_addr)?
    .run()
    .await
}
