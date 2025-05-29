package config

import (
	"os"

	"github.com/joho/godotenv"
)

type Config struct {
	Port          string
	DBPort        string
	DBHost        string
	DBUser        string
	DBName        string
	DBPassword    string
	JWTSecret     string
	REFRESHSecret string
}

func LoadConfig() (*Config, error) {
	_ = godotenv.Load()

	return &Config{
		Port:          os.Getenv("PORT"),
		DBPort:        os.Getenv("DB_PORT"),
		DBHost:        os.Getenv("DB_HOST"),
		DBUser:        os.Getenv("DB_USER"),
		DBPassword:    os.Getenv("DB_PASSWORD"),
		DBName:        os.Getenv("DB_NAME"),
		JWTSecret:     os.Getenv("JWT_SECRET"),
		REFRESHSecret: os.Getenv("REFRESH_SECRET"),
	}, nil
}
