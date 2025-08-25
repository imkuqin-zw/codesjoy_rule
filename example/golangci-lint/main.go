package main

import (
	"fmt"
	"os"
)

// Calculator provides basic arithmetic operations
type Calculator struct {
	name string
}

// NewCalculator creates a new calculator instance
func NewCalculator(name string) *Calculator {
	return &Calculator{
		name: name,
	}
}

// Add performs addition of two numbers
func (c *Calculator) Add(a, b int) int {
	return a + b
}

// Subtract performs subtraction of two numbers
func (c *Calculator) Subtract(a, b int) int {
	return a - b
}

// Multiply performs multiplication of two numbers
func (c *Calculator) Multiply(a, b int) int {
	return a * b
}

// Divide performs division of two numbers
func (c *Calculator) Divide(a, b int) (int, error) {
	if b == 0 {
		return 0, fmt.Errorf("division by zero")
	}
	return a / b, nil
}

// GetName returns the calculator name
func (c *Calculator) GetName() string {
	return c.name
}

func main() {
	calc := NewCalculator("MyCalculator")

	fmt.Printf("Calculator: %s\n", calc.GetName())

	// Test basic operations
	result := calc.Add(10, 5)
	fmt.Printf("10 + 5 = %d\n", result)

	result = calc.Subtract(10, 5)
	fmt.Printf("10 - 5 = %d\n", result)

	result = calc.Multiply(10, 5)
	fmt.Printf("10 * 5 = %d\n", result)

	result, err := calc.Divide(10, 5)
	if err != nil {
		fmt.Printf("Error: %v\n", err)
		os.Exit(1)
	}
	fmt.Printf("10 / 5 = %d\n", result)

	// Test division by zero
	_, err = calc.Divide(10, 0)
	if err != nil {
		fmt.Printf("Expected error: %v\n", err)
	}

	fmt.Println("Calculator operations completed successfully!")
}
