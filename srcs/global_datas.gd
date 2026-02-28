extends Node

var money :int = 0

signal money_amount_changed

func add_money(amount: int):
	money += amount
	money_amount_changed.emit()

func set_money(amount: int):
	money = amount
	money_amount_changed.emit()

func get_money():
	return money
