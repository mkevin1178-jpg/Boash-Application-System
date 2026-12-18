
package main

import (
	"fmt"
	"log"
	"net/http"
	"os"

	"api-bas/models"
)

func main() {
	fmt.Println("Halo, Golang!")

	db, err := models.ConnectDB()
	if err != nil {
		fmt.Fprintf(os.Stderr, "Gagal terhubung ke database: %v\n", err)
		os.Exit(1)
	}
	defer func() {
		if closeErr := db.Close(); closeErr != nil {
			fmt.Fprintf(os.Stderr, "Gagal menutup koneksi database: %v\n", closeErr)
		}
	}()

	mux := http.NewServeMux()
	RegisterRoutes(mux)

	fmt.Println("Server berjalan pada port 8080")
	log.Fatal(http.ListenAndServe(":8080", mux))
}
