class_name Wallet
extends Node
## The player's coins.

signal changed(coins: int)

var coins: int = 0:
	set(value):
		coins = value
		changed.emit(coins)


func try_spend(amount: int) -> bool:
	if coins < amount:
		return false
	coins -= amount
	return true
