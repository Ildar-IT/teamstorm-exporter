package teamstorm

import (
	"context"
	"encoding/json"
	"fmt"
	"io"
	"log/slog"
	"net/http"
	"net/http/cookiejar"
	"net/url"
	"path"
	"teamstorm-exporter/backend/internal/models"
	"time"
)


type Client struct {
	BaseURL    *url.URL
    SessionKey     string
    HTTPClient *http.Client
	SessionCookie * http.Cookie
	Logger     *slog.Logger // Добавляем логгер
}

func NewClient(baseURL, sessionKey string, logger *slog.Logger) (*Client, error) {

	if baseURL == "" {
		return nil, fmt.Errorf("baseURL is empty")
	}

	u, err := url.Parse(baseURL)
	if err != nil {
		return nil, fmt.Errorf("invalid baseURL: %w", err)
	}

	

	   jar, err := cookiejar.New(nil)
	   if err != nil {
		   return nil, err
	   }
	   
	   client := &Client{
        BaseURL:    u,
        SessionKey: sessionKey,
        HTTPClient: &http.Client{
			
            Timeout: 30 * time.Second,
            Jar:     jar, // Подключаем cookiejar
        },
		Logger: logger,
    }
	client.setInitialCookie()

	return client, nil
 
}


func (c *Client) setInitialCookie() {
	cookie := &http.Cookie{
		Name:     "session",
		Value:    c.SessionKey,
		HttpOnly: true,
		Path:     "/",
		Secure:   c.BaseURL.Scheme == "https",
	}

	c.HTTPClient.Jar.SetCookies(c.BaseURL, []*http.Cookie{cookie})
}


func (c *Client) GetProjects(ctx context.Context) (models.WorkspaceResponse, error) {
	req, err := c.newRequest(
		ctx,
		http.MethodPost,
		"admin/api/v1/workspaces/get",
		nil,
	)
	var data models.WorkspaceResponse

	if err != nil {
		return data, err
	}

	resp, err := c.HTTPClient.Do(req)
	if err != nil {
		return data, err
	}
	defer resp.Body.Close()

	c.Logger.Info("Response received",
		slog.Int("status_code", resp.StatusCode),
		slog.String("status", resp.Status),
	)

	if resp.StatusCode != http.StatusOK {
		body, _ := io.ReadAll(resp.Body)
		c.Logger.Error("API error body", slog.String("body", string(body)))
		return data, fmt.Errorf("API request failed with status: %d", resp.StatusCode)
	}

	if err := json.NewDecoder(resp.Body).Decode(&data); err != nil {
		return data, err
	}


	return data, nil
}


func (c *Client) newRequest(
	ctx context.Context,
	method string,
	endpoint string,
	body io.Reader,
) (*http.Request, error) {

	u := *c.BaseURL
	u.Path = path.Join(c.BaseURL.Path, endpoint)

	fullURL := u.String()

	c.Logger.Info("HTTP request",
		slog.String("method", method),
		slog.String("url", fullURL),
	)

	req, err := http.NewRequestWithContext(ctx, method, fullURL, body)
	if err != nil {
		return nil, err
	}

	req.Header.Set("Accept", "application/json")
	req.Header.Set("Content-Type", "application/json")

	return req, nil
}
func (c *Client) logPrettyJSON(message string, data interface{}) {
	pretty, err := json.MarshalIndent(data, "", "  ")
	if err != nil {
		c.Logger.Info(message, slog.Any("data", data))
		return
	}

	c.Logger.Info(message, slog.String("json", string(pretty)))
}
