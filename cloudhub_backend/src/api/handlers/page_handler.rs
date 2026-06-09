use actix_web::{web, HttpRequest, HttpResponse};
use uuid::Uuid;
use validator::Validate;

use crate::api::middleware::auth::extract_claims;
use crate::errors::AppError;
use crate::models::page::{CreatePageRequest, UpdatePageRequest};
use crate::services::page_service::PageService;

pub async fn list(
    svc: web::Data<PageService>,
    req: HttpRequest,
) -> Result<HttpResponse, AppError> {
    let claims = extract_claims(&req)?;
    let user_id: Uuid = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    let pages = svc.list(user_id).await?;
    Ok(HttpResponse::Ok().json(pages))
}

pub async fn get(
    svc: web::Data<PageService>,
    path: web::Path<Uuid>,
) -> Result<HttpResponse, AppError> {
    let page = svc.get(*path).await?;
    Ok(HttpResponse::Ok().json(page))
}

pub async fn create(
    svc: web::Data<PageService>,
    body: web::Json<CreatePageRequest>,
) -> Result<HttpResponse, AppError> {
    body.validate().map_err(|e| AppError::BadRequest(e.to_string()))?;
    let page = svc.create(body.into_inner()).await?;
    Ok(HttpResponse::Created().json(page))
}

pub async fn update(
    svc: web::Data<PageService>,
    path: web::Path<Uuid>,
    body: web::Json<UpdatePageRequest>,
) -> Result<HttpResponse, AppError> {
    body.validate().map_err(|e| AppError::BadRequest(e.to_string()))?;
    let page = svc.update(*path, body.into_inner()).await?;
    Ok(HttpResponse::Ok().json(page))
}

pub async fn delete(
    svc: web::Data<PageService>,
    path: web::Path<Uuid>,
) -> Result<HttpResponse, AppError> {
    svc.delete(*path).await?;
    Ok(HttpResponse::NoContent().finish())
}
