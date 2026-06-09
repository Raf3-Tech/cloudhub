use actix_web::{web, HttpRequest, HttpResponse};

use crate::api::middleware::auth::extract_claims;
use crate::errors::AppError;
use crate::services::analytics_service::AnalyticsService;

pub async fn get_analytics(
    svc: web::Data<AnalyticsService>,
    req: HttpRequest,
    query: web::Query<std::collections::HashMap<String, String>>,
) -> Result<HttpResponse, AppError> {
    extract_claims(&req)?;
    let website_id = query.get("website_id").map(|s| s.as_str()).unwrap_or("all");
    let data = svc.get_analytics(website_id).await?;
    Ok(HttpResponse::Ok().json(data))
}

pub async fn get_security_report(
    svc: web::Data<AnalyticsService>,
    req: HttpRequest,
    query: web::Query<std::collections::HashMap<String, String>>,
) -> Result<HttpResponse, AppError> {
    extract_claims(&req)?;
    let website_id = query.get("website_id").map(|s| s.as_str()).unwrap_or("all");
    let report = svc.get_security_report(website_id).await?;
    Ok(HttpResponse::Ok().json(report))
}

pub async fn get_admin_dashboard(
    svc: web::Data<AnalyticsService>,
    req: HttpRequest,
) -> Result<HttpResponse, AppError> {
    let claims = extract_claims(&req)?;
    if claims.role != "admin" {
        return Err(AppError::Forbidden("Admin access required".to_string()));
    }
    let dashboard = svc.get_admin_dashboard().await?;
    Ok(HttpResponse::Ok().json(dashboard))
}
