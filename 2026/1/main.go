package main

import (
	"log"
	"os"
)

func main() {
	file, err := os.ReadFile("data.txt")
	if err != nil {
		log.Panicf("No se pudo leer el archivo\n")
	}
}
