#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""Модель устройства по варианту 3 лабораторной работы №1 (САПР, ПЛИС Altera).

Устройство состоит из двух блоков:
  * cnt_johnson — 4-разрядный счётчик Джонсона (8 состояний);
  * rsp         — распределитель сигналов, формирующий последовательность
                  y = 2, 2, 1, 3, 2, 3, 1, 3, ...

Программа повторяет поведение схемы, собранной в Quartus II, и позволяет
проверить соответствие выходной последовательности варианту задания.

Запуск:            python johnson_sequence.py
Только проверка:   python johnson_sequence.py --check
"""

import argparse

SEQUENCE = (2, 2, 1, 3, 2, 3, 1, 3)          # последовательность по варианту 3
ONE_HOT = {1: 0b001, 2: 0b010, 3: 0b100}     # y -> Y[2..0]

# Полный цикл состояний 4-разрядного счётчика Джонсона
JOHNSON_STATES = (0b0000, 0b1000, 0b1100, 0b1110,
                  0b1111, 0b0111, 0b0011, 0b0001)


def distributor(q: int) -> int:
    """Распределитель сигналов: состояние счётчика -> код Y[2..0]."""
    return ONE_HOT[SEQUENCE[JOHNSON_STATES.index(q)]]


def johnson_next(q: int) -> int:
    """Следующее состояние счётчика: сдвиг вправо с инверсией обратной связи."""
    return ((~q & 1) << 3) | (q >> 1)


def states(start: int = 0b0000) -> list:
    """Полный цикл состояний счётчика Джонсона, начиная с start."""
    q, result = start, []
    for _ in range(8):
        result.append(q)
        q = johnson_next(q)
    return result


def collected_sequence() -> list:
    """Последовательность значений y за полный цикл работы устройства."""
    return [SEQUENCE[JOHNSON_STATES.index(q)] for q in states()]


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description="Модель устройства (вариант 3)")
    parser.add_argument("--check", action="store_true",
                        help="только проверить последовательность, без таблицы")
    args = parser.parse_args(argv)

    if not args.check:
        print("Вариант 3: счётчик Джонсона + распределитель сигналов")
        print("Плата DE1 (EP2C20F484C7), вход C = KEY[3],"
              " выходы Y[2..0] -> LEDG[3..1]")
        print()
        print(" Q3 Q2 Q1 Q0 |  Q  | y | Y2 Y1 Y0")
        print("-------------+-----+---+---------")

        for q in states():
            y = SEQUENCE[JOHNSON_STATES.index(q)]
            code = distributor(q)
            print(f"  {q >> 3 & 1}  {q >> 2 & 1}  {q >> 1 & 1}  {q & 1} | {q:04b} | {y} |"
                  f"  {code >> 2 & 1}  {code >> 1 & 1}  {code & 1}")

        print()

    produced = collected_sequence()
    if tuple(produced) == SEQUENCE:
        print("OK: последовательность соответствует варианту:", tuple(produced))
        return 0

    print("ОШИБКА: получена последовательность", tuple(produced),
          "ожидалась", SEQUENCE)
    return 1


if __name__ == "__main__":
    raise SystemExit(main())
