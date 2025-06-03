package redis

import (
	"context"
	"fmt"
	"strconv"
	"strings"

	"acousticsapp/internal/database"

	"gorm.io/gorm"
)

func SyncViewCountsToPostgres(db *gorm.DB) error {
	ctx := context.Background()
	iter := Client.Scan(ctx, 0, "product:*:view_count", 0).Iterator()

	for iter.Next(ctx) {
		key := iter.Val()
		productID := strings.Split(key, ":")[1]

		countStr, err := Client.Get(ctx, key).Result()
		if err != nil {
			continue
		}

		count, err := strconv.Atoi(countStr)
		if err != nil || count <= 0 {
			continue
		}

		idUint, err := strconv.ParseUint(productID, 10, 64)
		if err != nil {
			continue
		}

		err = db.Model(&database.Product{}).
			Where("id = ?", idUint).
			UpdateColumn("view_count", gorm.Expr("view_count + ?", count)).Error
		if err != nil {
			fmt.Printf("Ошибка обновления view_count для продукта %s: %v\n", productID, err)
			continue
		}

		_ = Client.Del(ctx, key).Err()
	}

	if err := iter.Err(); err != nil {
		return err
	}
	return nil
}
