set shell := ["bash", "-euc"]

version := "0.1.0"

default:
    @just --list

# Prepara las fuentes desde los repos hermanos (lo confirmado en Git) en sources/.
sources:
    tools/sources.sh {{ version }}

# Construye, instala, comprueba y desinstala los paquetes de Arch en Docker.
check-arch: sources
    tests/arch.sh
