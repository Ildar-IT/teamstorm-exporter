package main

import (
	"fmt"
	"log"
	"log/slog"
	"os"
	"teamstorm-exporter/backend/internal/config/logger"
	"teamstorm-exporter/backend/pkg/teamstorm"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/joho/godotenv"
)

func main() {
    // Загружаем переменные окружения
    if err := godotenv.Load(); err != nil {
        log.Printf("Warning: .env file not found")
    }
    logg := logger.SetupLogger("local")
    client, err := teamstorm.NewClient(os.Getenv("TEAMSTORM_API_URL"), os.Getenv("TEAMSTORM_SESSION_KEY"), logg)
    if(err != nil) {
        logg.Error("Failed to init teamstorm Client", slog.Any("error", err))
    }
    // Настраиваем роутер
    router := gin.Default()

    router.GET("/api/projects", func(ctx *gin.Context) {
        projects, err := client.GetProjects(ctx)
        if(err != nil) {
            logg.Error("Failed to get projects", slog.Any("error", err))
            // Возвращаем ошибку клиенту
			ctx.JSON(500, gin.H{
				"error":   "Failed to fetch projects",
				"details": err.Error(),
				"success": false,
			})
			return
        }
        	// Логируем полученные данные
            logg.Info("Successfully fetched projects",
        slog.Int("status_code", 200),
        slog.Any("data_type", fmt.Sprintf("%T", projects)),
    )

    	// Возвращаем успешный ответ с проектами в body
		ctx.JSON(200, gin.H{
			"success":  true,
			"data":     projects,
			"message":  "Projects retrieved successfully",
			"metadata": gin.H{
				"timestamp": time.Now().Format(time.RFC3339),
			},
		})
    })

    // Запускаем сервер
    port := os.Getenv("PORT")
    if port == "" {
        port = "8080"
    }

    logg.Info("Server started ", slog.String("port", port))
    if err := router.Run(":" + port); err != nil {
        logg.Error("Failed to start server", slog.Any("error", err))
    }

}