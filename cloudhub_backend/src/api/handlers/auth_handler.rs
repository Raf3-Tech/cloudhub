use actix_web::{web, HttpRequest, HttpResponse};
use validator::Validate;

use crate::api::middleware::auth::extract_claims;
use crate::errors::AppError;
use crate::models::user::{ForgotPasswordRequest, LoginRequest, RegisterRequest};
use crate::services::auth_service::AuthService;

pub async fn register(
    svc: web::Data<AuthService>,
    body: web::Json<RegisterRequest>,
) -> Result<HttpResponse, AppError> {
    body.validate().map_err(|e| AppError::BadRequest(e.to_string()))?;
    let result = svc.register(body.into_inner()).await?;
    Ok(HttpResponse::Created().json(result))
}

pub async fn login(
    svc: web::Data<AuthService>,
    body: web::Json<LoginRequest>,
) -> Result<HttpResponse, AppError> {
    body.validate().map_err(|e| AppError::BadRequest(e.to_string()))?;
    let result = svc.login(body.into_inner()).await?;
    Ok(HttpResponse::Ok().json(result))
}

pub async fn forgot_password(
    svc: web::Data<AuthService>,
    body: web::Json<ForgotPasswordRequest>,
) -> Result<HttpResponse, AppError> {
    body.validate().map_err(|e| AppError::BadRequest(e.to_string()))?;
    let msg = svc.forgot_password(&body.email).await?;
    Ok(HttpResponse::Ok().json(serde_json::json!({ "message": msg })))
}

pub async fn get_profile(
    svc: web::Data<AuthService>,
    req: HttpRequest,
) -> Result<HttpResponse, AppError> {
    let claims = extract_claims(&req)?;
    let user_id = claims.sub.parse().map_err(|_| AppError::Unauthorized("Invalid token".to_string()))?;
    let profile = svc.get_profile(user_id).await?;
    Ok(HttpResponse::Ok().json(profile))
}
