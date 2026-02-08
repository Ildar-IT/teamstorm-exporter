package export

import (
	"teamstorm-exporter/backend/pkg/teamstorm"
)

type Exporter struct {
    client *teamstorm.Client
}

func NewExporter(client *teamstorm.Client) *Exporter {
    return &Exporter{client: client}
}


