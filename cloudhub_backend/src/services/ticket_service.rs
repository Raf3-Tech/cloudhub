use uuid::Uuid;
use crate::errors::AppError;
use crate::models::ticket::{CreateTicketRequest, Ticket, UpdateTicketRequest};
use crate::repositories::ticket_repo::TicketRepository;

pub struct TicketService {
    repo: TicketRepository,
}

impl TicketService {
    pub fn new(repo: TicketRepository) -> Self {
        Self { repo }
    }

    pub async fn list(&self, user_id: Uuid) -> Result<Vec<Ticket>, AppError> {
        self.repo.find_all_by_user(user_id).await.map_err(AppError::InternalError)
    }

    pub async fn get(&self, id: Uuid, user_id: Uuid) -> Result<Ticket, AppError> {
        let ticket = self.repo.find_by_id(id).await
            .map_err(AppError::InternalError)?
            .ok_or_else(|| AppError::NotFound("Ticket not found".to_string()))?;
        if ticket.user_id != user_id {
            return Err(AppError::Forbidden("Access denied".to_string()));
        }
        Ok(ticket)
    }

    pub async fn create(&self, user_id: Uuid, req: CreateTicketRequest) -> Result<Ticket, AppError> {
        let valid_priorities = ["low", "medium", "high", "critical"];
        if let Some(ref p) = req.priority {
            if !valid_priorities.contains(&p.as_str()) {
                return Err(AppError::BadRequest("Invalid priority. Use: low, medium, high, critical".to_string()));
            }
        }
        self.repo.create(user_id, &req).await.map_err(AppError::InternalError)
    }

    pub async fn update(&self, id: Uuid, req: UpdateTicketRequest) -> Result<Ticket, AppError> {
        let valid_statuses = ["open", "in_progress", "resolved", "closed"];
        if let Some(ref s) = req.status {
            if !valid_statuses.contains(&s.as_str()) {
                return Err(AppError::BadRequest("Invalid status. Use: open, in_progress, resolved, closed".to_string()));
            }
        }
        self.repo.update(id, &req).await
            .map_err(AppError::InternalError)?
            .ok_or_else(|| AppError::NotFound("Ticket not found".to_string()))
    }
}
