package main

import (
	"cart/tic80"
	"fmt"
	"strconv"
)

var nums []int

//go:export BOOT
func BOOT() {
	tic80.Init()
}

//go:export TIC
func TIC() {
	if nums == nil {
		nums = make([]int, 0, 10)
		for i := 0; i < 5; i++ {
			nums = append(nums, i)
		}
	}

	tic80.Cls(0)
	tic80.Rectb(0, 0, 128, 128, 7)
	tic80.Print(strconv.Itoa(len(nums)), 10, 10)
	tic80.Print(fmt.Sprint(len(nums)), 10, 30)
}
