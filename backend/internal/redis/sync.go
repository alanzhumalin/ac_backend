package redis

import (
	"context"
	"log"
	"strconv"
	"strings"
	"time"

	"acousticsapp/internal/database"

	"github.com/redis/go-redis/v9"
	"gorm.io/gorm"
)

const maxRetries = 3

func SyncViewCountsToPostgres(db *gorm.DB) error {
	ctx := context.Background()
	iter := Client.Scan(ctx, 0, "product:*:view_count", 0).Iterator()
	synced := 0
	skipped := 0
	failedKeys := []string{}

	for iter.Next(ctx) {
		key := iter.Val()
		productID := strings.Split(key, ":")[1]

		var countStr string
		var err error
		for i := 0; i < maxRetries; i++ {
			countStr, err = Client.Get(ctx, key).Result()
			if err == nil {
				break
			}
			time.Sleep(100 * time.Millisecond)
		}
		if err != nil {
			failedKeys = append(failedKeys, key)
			continue
		}

		count, err := strconv.Atoi(countStr)
		if err != nil || count <= 0 {
			skipped++
			continue
		}

		idUint, err := strconv.ParseUint(productID, 10, 64)
		if err != nil {
			skipped++
			continue
		}

		err = db.Model(&database.Product{}).
			Where("id = ?", idUint).
			UpdateColumn("view_count", gorm.Expr("view_count + ?", count)).Error
		if err != nil {
			log.Printf("Ошибка обновления view_count для продукта %s: %v\n", productID, err)
			failedKeys = append(failedKeys, key)
			continue
		}

		_ = Client.Del(ctx, key).Err()
		synced++
	}

	if err := iter.Err(); err != nil {
		return err
	}

	log.Printf("✔️ SyncViewCounts: synced=%d skipped=%d failed=%d\n", synced, skipped, len(failedKeys))
	if len(failedKeys) > 0 {
		log.Printf("⚠️ Ошибочные ключи: %v\n", failedKeys)
	}
	return nil
}

func SyncMostWatchedCategoryToPostgres(db *gorm.DB) error {
	ctx := context.Background()
	iter := Client.Scan(ctx, 0, "user:*:category_views", 0).Iterator()
	synced := 0
	skipped := 0
	failedKeys := []string{}

	for iter.Next(ctx) {
		key := iter.Val()
		parts := strings.Split(key, ":")
		if len(parts) != 3 {
			skipped++
			continue
		}
		userIDStr := parts[1]
		userID, err := strconv.ParseUint(userIDStr, 10, 64)
		if err != nil {
			skipped++
			continue
		}

		var result []redis.Z
		for i := 0; i < maxRetries; i++ {
			result, err = Client.ZRevRangeWithScores(ctx, key, 0, 0).Result()
			if err == nil {
				break
			}
			time.Sleep(100 * time.Millisecond)
		}
		if err != nil || len(result) == 0 {
			failedKeys = append(failedKeys, key)
			continue
		}

		categoryIDStr, ok := result[0].Member.(string)
		if !ok {
			skipped++
			continue
		}

		categoryID, err := strconv.ParseUint(categoryIDStr, 10, 64)
		if err != nil {
			skipped++
			continue
		}

		err = db.Model(&database.User{}).
			Where("id = ?", userID).
			Update("most_watched_category", categoryID).Error
		if err != nil {
			log.Printf("Ошибка обновления most_watched_category для пользователя %d: %v\n", userID, err)
			failedKeys = append(failedKeys, key)
			continue
		}

		_ = Client.Del(ctx, key).Err()
		synced++
	}

	if err := iter.Err(); err != nil {
		return err
	}

	log.Printf("✔️ SyncMostWatchedCategory: synced=%d skipped=%d failed=%d\n", synced, skipped, len(failedKeys))
	if len(failedKeys) > 0 {
		log.Printf("⚠️ Ошибочные ключи: %v\n", failedKeys)
	}
	return nil
}
