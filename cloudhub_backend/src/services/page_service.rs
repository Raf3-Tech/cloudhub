use uuid::Uuid;
use crate::errors::AppError;
use crate::models::page::{is_valid_slug, CreatePageRequest, Page, UpdatePageRequest};
use crate::repositories::page_repo::PageRepository;

pub struct PageService {
    repo: PageRepository,
}

impl PageService {
    pub fn new(repo: PageRepository) -> Self {
        Self { repo }
    }

    pub async fn list(&self, user_id: Uuid) -> Result<Vec<Page>, AppError> {
        self.repo.find_all(user_id).await.map_err(AppError::InternalError)
    }

    pub async fn get(&self, id: Uuid) -> Result<Page, AppError> {
        self.repo.find_by_id(id).await
            .map_err(AppError::InternalError)?
            .ok_or_else(|| AppError::NotFound("Page not found".to_string()))
    }

    pub async fn create(&self, req: CreatePageRequest) -> Result<Page, AppError> {
        if !is_valid_slug(&req.slug) {
            return Err(AppError::BadRequest("Slug must be lowercase alphanumeric with hyphens only".to_string()));
        }
        self.repo.create(&req).await.map_err(AppError::InternalError)
    }

    pub async fn update(&self, id: Uuid, req: UpdatePageRequest) -> Result<Page, AppError> {
        self.repo.update(id, &req).await
            .map_err(AppError::InternalError)?
            .ok_or_else(|| AppError::NotFound("Page not found".to_string()))
    }

    pub async fn delete(&self, id: Uuid) -> Result<(), AppError> {
        let deleted = self.repo.delete(id).await.map_err(AppError::InternalError)?;
        if !deleted {
            return Err(AppError::NotFound("Page not found".to_string()));
        }
        Ok(())
    }
}
