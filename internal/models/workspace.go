package models

import "time"


type WorkspaceResponse struct {
    Workspaces []Workspace `json:"workspaces"`
}

type Workspace struct {
    TenantID    string    `json:"tenantId"`
    WorkspaceID string    `json:"workspaceId"`
    Name        string    `json:"name"`
    Key         string    `json:"key"`
    Description string    `json:"description"`
    CreatedBy   string    `json:"createdBy"`
    CreationDate time.Time `json:"creationDate"`
    UpdateDate  time.Time `json:"updateDate"`
    Modules     []string  `json:"modules"`
}