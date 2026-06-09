use uuid::Uuid;
use crate::errors::AppError;
use crate::models::domain::{CreateDomainRequest, Domain, UpdateDomainRequest};
use crate::repositories::domain_repo::DomainRepository;

pub struct DomainService {
    repo: DomainRepository,
}

impl DomainService {
    pub fn new(repo: DomainRepository) -> Self {
        Self { repo }
    }

    pub async fn list(&self, user_id: Uuid) -> Result<Vec<Domain>, AppError> {
        self.repo.find_all_by_user(user_id).await.map_err(AppError::InternalError)
    }

    pub async fn create(&self, user_id: Uuid, req: CreateDomainRequest) -> Result<Domain, AppError> {
        self.repo.create(user_id, &req).await.map_err(AppError::InternalError)
    }

    pub async fn update(&self, id: Uuid, user_id: Uuid, req: UpdateDomainRequest) -> Result<Domain, AppError> {
        self.repo.update(id, user_id, &req).await
            .map_err(AppError::InternalError)?
            .ok_or_else(|| AppError::NotFound("Domain not found".to_string()))
    }

    pub async fn delete(&self, id: Uuid, user_id: Uuid) -> Result<(), AppError> {
        let deleted = self.repo.delete(id, user_id).await.map_err(AppError::InternalError)?;
        if !deleted {
            return Err(AppError::NotFound("Domain not found".to_string()));
        }
        Ok(())
    }
}
