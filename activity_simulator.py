#!/usr/bin/env python3
"""Simulador de atividade de computador.

Move o mouse e pressiona teclas inofensivas em intervalos aleatorios,
para simular o uso do computador por uma pessoa real (evitar bloqueio
de tela / status "ausente" durante pausas curtas).

Uso:
    pip install -r requirements-activity-simulator.txt
    python activity_simulator.py

Pressione Ctrl+C para encerrar. Como medida de seguranca, o pyautogui
aborta automaticamente (FAILSAFE) se voce mover o mouse ate o canto
superior esquerdo da tela.
"""

from __future__ import annotations

import argparse
import random
import sys
import time
from datetime import datetime

try:
    import pyautogui
except ImportError:
    sys.exit(
        "Dependencia 'pyautogui' nao encontrada.\n"
        "Instale com: pip install -r requirements-activity-simulator.txt"
    )

# Teclas que nao alteram nenhum documento ou aplicativo aberto.
HARMLESS_KEYS = ["shift", "ctrl", "alt"]


def log(message: str) -> None:
    timestamp = datetime.now().strftime("%H:%M:%S")
    print(f"[{timestamp}] {message}")


def jiggle_mouse(move_range: int) -> None:
    """Move o mouse um pouco e volta para a posicao original."""
    start_x, start_y = pyautogui.position()
    dx = random.randint(-move_range, move_range)
    dy = random.randint(-move_range, move_range)

    duration = random.uniform(0.2, 0.6)
    pyautogui.moveRel(dx, dy, duration=duration)
    pyautogui.moveRel(-dx, -dy, duration=duration)
    log(f"Mouse movido a partir de ({start_x}, {start_y}), deslocamento ({dx}, {dy})")


def tap_harmless_key() -> None:
    """Pressiona uma tecla modificadora isolada (nao digita nada)."""
    key = random.choice(HARMLESS_KEYS)
    pyautogui.press(key)
    log(f"Tecla pressionada: {key}")


def run(min_interval: float, max_interval: float, move_range: int, duration_minutes: float | None) -> None:
    log("Simulador de atividade iniciado. Pressione Ctrl+C para parar.")
    log(f"Intervalo entre acoes: {min_interval}s - {max_interval}s")

    end_time = time.monotonic() + duration_minutes * 60 if duration_minutes else None

    try:
        while True:
            if end_time and time.monotonic() >= end_time:
                log("Duracao configurada atingida. Encerrando.")
                break

            if random.random() < 0.85:
                jiggle_mouse(move_range)
            else:
                tap_harmless_key()

            wait = random.uniform(min_interval, max_interval)
            time.sleep(wait)
    except KeyboardInterrupt:
        log("Interrompido pelo usuario. Encerrando.")


def parse_args() -> argparse.Namespace:
    parser = argparse.ArgumentParser(description="Simula o uso do computador por uma pessoa real.")
    parser.add_argument("--min-interval", type=float, default=20.0, help="Intervalo minimo entre acoes, em segundos (padrao: 20)")
    parser.add_argument("--max-interval", type=float, default=90.0, help="Intervalo maximo entre acoes, em segundos (padrao: 90)")
    parser.add_argument("--move-range", type=int, default=40, help="Deslocamento maximo do mouse, em pixels (padrao: 40)")
    parser.add_argument("--duration", type=float, default=None, help="Duracao total em minutos (padrao: roda indefinidamente ate Ctrl+C)")
    return parser.parse_args()


def main() -> None:
    args = parse_args()

    if args.min_interval <= 0 or args.max_interval <= 0:
        sys.exit("Os intervalos precisam ser maiores que zero.")
    if args.min_interval > args.max_interval:
        sys.exit("--min-interval nao pode ser maior que --max-interval.")

    run(args.min_interval, args.max_interval, args.move_range, args.duration)


if __name__ == "__main__":
    main()
