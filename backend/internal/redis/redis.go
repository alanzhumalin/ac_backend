package redis

import (
	"context"
	"fmt"

	"github.com/redis/go-redis/v9"
)

var Client *redis.Client

func InitRedis(addr, password string, db int) error {
	Client = redis.NewClient(&redis.Options{
		Addr:     addr,
		Password: password,
		DB:       db,
	})

	if _, err := Client.Ping(context.Background()).Result(); err != nil {
		return fmt.Errorf("ошибка подключения к Redis: %w", err)
	}

	return nil
}
