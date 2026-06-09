use anyhow::Result;
use chrono::{Duration, Utc};
use jsonwebtoken::{decode, encode, DecodingKey, EncodingKey, Header, Validation};
use uuid::Uuid;

use crate::config::Config;
use crate::errors::AppError;
use crate::models::user::{AuthResponse, Claims, LoginRequest, RegisterRequest, User, UserProfile};
use crate::repositories::user_repo::UserRepository;

pub struct AuthService {
    repo: UserRepository,
    config: Config,
}

impl AuthService {
    pub fn new(repo: UserRepository, config: Config) -> Self {
        Self { repo, config }
    }

    pub async fn register(&self, req: RegisterRequest) -> Result<AuthResponse, AppError> {
        if self.repo.email_exists(&req.email).await.map_err(AppError::InternalError)? {
            return Err(AppError::BadRequest("Email already registered".to_string()));
        }

        let password_hash = bcrypt::hash(&req.password, bcrypt::DEFAULT_COST)
            .map_err(|e| AppError::InternalError(anyhow::anyhow!(e)))?;

        let user = self.repo
            .create(&req.email, &password_hash, &req.full_name, "customer")
            .await
            .map_err(AppError::InternalError)?;

        let token = self.generate_token(&user)?;
        Ok(AuthResponse {
            token,
            user: user.into(),
        })
    }

    pub async fn login(&self, req: LoginRequest) -> Result<AuthResponse, AppError> {
        let user = self.repo
            .find_by_email(&req.email)
            .await
            .map_err(AppError::InternalError)?
            .ok_or_else(|| AppError::Unauthorized("Invalid email or password".to_string()))?;

        let valid = bcrypt::verify(&req.password, &user.password_hash)
            .map_err(|e| AppError::InternalError(anyhow::anyhow!(e)))?;

        if !valid {
            return Err(AppError::Unauthorized("Invalid email or password".to_string()));
        }

        if !user.is_active {
            return Err(AppError::Unauthorized("Account is deactivated".to_string()));
        }

        let token = self.generate_token(&user)?;
        Ok(AuthResponse {
            token,
            user: user.into(),
        })
    }

    pub async fn get_profile(&self, user_id: Uuid) -> Result<UserProfile, AppError> {
        let user = self.repo
            .find_by_id(user_id)
            .await
            .map_err(AppError::InternalError)?
            .ok_or_else(|| AppError::NotFound("User not found".to_string()))?;
        Ok(user.into())
    }

    pub async fn forgot_password(&self, email: &str) -> Result<String, AppError> {
        // In production: generate reset token, send email
        let exists = self.repo
            .email_exists(email)
            .await
            .map_err(AppError::InternalError)?;

        // Always return success to prevent email enumeration
        let _ = exists;
        Ok("If this email exists, a password reset link has been sent.".to_string())
    }

    pub fn verify_token(&self, token: &str) -> Result<Claims, AppError> {
        let token_data = decode::<Claims>(
            token,
            &DecodingKey::from_secret(self.config.jwt_secret.as_bytes()),
            &Validation::default(),
        )
        .map_err(|_| AppError::Unauthorized("Invalid or expired token".to_string()))?;
        Ok(token_data.claims)
    }

    fn generate_token(&self, user: &User) -> Result<String, AppError> {
        let now = Utc::now();
        let expiry = now + Duration::hours(self.config.jwt_expiry_hours);

        let claims = Claims {
            sub: user.id.to_string(),
            email: user.email.clone(),
            role: user.role.clone(),
            exp: expiry.timestamp() as usize,
            iat: now.timestamp() as usize,
        };

        encode(
            &Header::default(),
            &claims,
            &EncodingKey::from_secret(self.config.jwt_secret.as_bytes()),
        )
        .map_err(|e| AppError::InternalError(anyhow::anyhow!(e)))
    }
}
