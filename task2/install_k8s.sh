#!/bin/bash

# =================================================================
# Скрипт для встановлення програмних компонентів (Завдання №2)
# Виконав: Войтюк (Vojtiuk)
# =================================================================

echo "--- Початок встановлення компонентів ---"

# 1. Оновлення пакетів системи (Ubuntu 24)
sudo apt-get update -y [cite: 16]

# 2. Встановлення Docker (як драйвер для Minikube)
# Вимога №28: Використання Docker як середовища контейнеризації
sudo apt-get install -y docker.io
sudo systemctl enable --now docker

# 3. Встановлення Minikube (Вимога №34)
# Завантаження останньої версії для архітектури amd64
curl -LO https://github.com/kubernetes/minikube/releases/latest/download/minikube-linux-amd64
sudo install minikube-linux-amd64 /usr/local/bin/minikube

# 4. Встановлення Kubectl (Вимога №33)
# Інструмент для керування кластером Kubernetes
sudo snap install kubectl --classic [cite: 33]

# 5. Встановлення Helm (Вимога №35)
# Пакетний менеджер для Kubernetes
sudo snap install helm --classic

# 6. Запуск Minikube (Вимога №27)
# Використовуємо драйвер docker та прапор --force для роботи від root
minikube start --driver=docker --force

# 7. Перевірка встановлення (Вимога №38)
echo "--- Перевірка статусів ---"
kubectl get nodes
minikube status

echo "--- Встановлення завершено успішно ---"