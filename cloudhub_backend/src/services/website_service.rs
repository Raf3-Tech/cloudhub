use anyhow::Result;
use uuid::Uuid;

use crate::errors::AppError;
use crate::models::website::{CreateWebsiteRequest, UpdateWebsiteRequest, Website};
use crate::repositories::website_repo::WebsiteRepository;

pub struct WebsiteService {
    repo: WebsiteRepository,
}

impl WebsiteService {
    pub fn new(repo: WebsiteRepository) -> Self {
        Self { repo }
    }

    pub async fn list(&self, user_id: Uuid) -> Result<Vec<Website>, AppError> {
        self.repo.find_all_by_user(user_id).await.map_err(AppError::InternalError)
    }

    pub async fn get(&self, id: Uuid, user_id: Uuid) -> Result<Website, AppError> {
        let w = self.repo.find_by_id(id).await.map_err(AppError::InternalError)?
            .ok_or_else(|| AppError::NotFound("Website not found".to_string()))?;
        if w.user_id != user_id {
            return Err(AppError::Forbidden("Access denied".to_string()));
        }
        Ok(w)
    }

    pub async fn create(&self, user_id: Uuid, req: CreateWebsiteRequest) -> Result<Website, AppError> {
        self.repo.create(user_id, &req).await.map_err(AppError::InternalError)
    }

    pub async fn update(&self, id: Uuid, user_id: Uuid, req: UpdateWebsiteRequest) -> Result<Website, AppError> {
        self.repo.update(id, user_id, &req).await
            .map_err(AppError::InternalError)?
            .ok_or_else(|| AppError::NotFound("Website not found".to_string()))
    }

    pub async fn delete(&self, id: Uuid, user_id: Uuid) -> Result<(), AppError> {
        let deleted = self.repo.delete(id, user_id).await.map_err(AppError::InternalError)?;
        if !deleted {
            return Err(AppError::NotFound("Website not found".to_string()));
        }
        Ok(())
    }
}
