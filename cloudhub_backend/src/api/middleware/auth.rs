use actix_web::{
    dev::{forward_ready, Service, ServiceRequest, ServiceResponse, Transform},
    Error, HttpMessage,
};
use futures_util::future::{ready, LocalBoxFuture, Ready};
use std::rc::Rc;

use crate::config::Config;
use crate::errors::AppError;
use crate::models::user::Claims;

pub struct AuthMiddleware {
    config: Config,
    required_role: Option<String>,
}

impl AuthMiddleware {
    pub fn new(config: Config) -> Self {
        Self { config, required_role: None }
    }

    pub fn admin_only(config: Config) -> Self {
        Self { config, required_role: Some("admin".to_string()) }
    }
}

impl<S, B> Transform<S, ServiceRequest> for AuthMiddleware
where
    S: Service<ServiceRequest, Response = ServiceResponse<B>, Error = Error> + 'static,
    B: 'static,
{
    type Response = ServiceResponse<B>;
    type Error = Error;
    type Transform = AuthMiddlewareService<S>;
    type InitError = ();
    type Future = Ready<Result<Self::Transform, Self::InitError>>;

    fn new_transform(&self, service: S) -> Self::Future {
        ready(Ok(AuthMiddlewareService {
            service: Rc::new(service),
            config: self.config.clone(),
            required_role: self.required_role.clone(),
        }))
    }
}

pub struct AuthMiddlewareService<S> {
    service: Rc<S>,
    config: Config,
    required_role: Option<String>,
}

impl<S, B> Service<ServiceRequest> for AuthMiddlewareService<S>
where
    S: Service<ServiceRequest, Response = ServiceResponse<B>, Error = Error> + 'static,
    B: 'static,
{
    type Response = ServiceResponse<B>;
    type Error = Error;
    type Future = LocalBoxFuture<'static, Result<Self::Response, Self::Error>>;

    forward_ready!(service);

    fn call(&self, req: ServiceRequest) -> Self::Future {
        let svc = self.service.clone();
        let config = self.config.clone();
        let required_role = self.required_role.clone();

        Box::pin(async move {
            let auth_header = req
                .headers()
                .get("Authorization")
                .and_then(|v| v.to_str().ok())
                .and_then(|v| v.strip_prefix("Bearer "));

            let token = match auth_header {
                Some(t) => t.to_string(),
                None => {
                    return Err(AppError::Unauthorized("Missing Authorization header".to_string()).into());
                }
            };

            let claims = verify_jwt(&token, &config.jwt_secret)?;

            if let Some(role) = required_role {
                if claims.role != role {
                    return Err(AppError::Forbidden("Admin access required".to_string()).into());
                }
            }

            req.extensions_mut().insert(claims);
            svc.call(req).await
        })
    }
}

fn verify_jwt(token: &str, secret: &str) -> Result<Claims, Error> {
    use jsonwebtoken::{decode, DecodingKey, Validation};

    decode::<Claims>(
        token,
        &DecodingKey::from_secret(secret.as_bytes()),
        &Validation::default(),
    )
    .map(|d| d.claims)
    .map_err(|_| AppError::Unauthorized("Invalid or expired token".to_string()).into())
}

pub fn extract_claims(req: &actix_web::HttpRequest) -> Result<Claims, AppError> {
    req.extensions()
        .get::<Claims>()
        .cloned()
        .ok_or_else(|| AppError::Unauthorized("Unauthenticated".to_string()))
}
