package models

import (
	"database/sql"
	"fmt"
	"os"

	_ "github.com/go-sql-driver/mysql"
)

// getEnv mengambil nilai environment variable atau mengembalikan nilai default jika tidak tersedia.
func getEnv(key, fallback string) string {
	if value, ok := os.LookupEnv(key); ok {
		return value
	}
	return fallback
}

// ConnectDB membuka dan memverifikasi koneksi ke database MySQL menggunakan konfigurasi environment variable
// dengan fallback default laboratorium.
func ConnectDB() (*sql.DB, error) {
	dbUser := getEnv("DB_USER", "root")
	dbPass := getEnv("DB_PASS", "")
	dbHost := getEnv("DB_HOST", "localhost")
	dbPort := getEnv("DB_PORT", "3306")
	dbName := getEnv("DB_NAME", "bas")

	dsn := fmt.Sprintf("%s:%s@tcp(%s:%s)/%s?charset=utf8mb4&parseTime=True&loc=Local",
		dbUser, dbPass, dbHost, dbPort, dbName,
	)

	db, err := sql.Open("mysql", dsn)
	if err != nil {
		return nil, fmt.Errorf("gagal membuka koneksi database %s: %w", dbName, err)
	}

	if err := db.Ping(); err != nil {
		_ = db.Close()
		return nil, fmt.Errorf("gagal melakukan ping ke database %s: %w", dbName, err)
	}

	fmt.Printf("Koneksi ke database %s berhasil\n", dbName)
	return db, nil
}
