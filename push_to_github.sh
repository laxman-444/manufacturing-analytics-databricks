#!/usr/bin/env bash
# Usage: ./push_to_github.sh https://github.com/<your-username>/manufacturing-analytics-databricks.git
set -e
git init -b main
git add .
git commit -m "Initial commit: Manufacturing Production & Quality Analytics (Databricks medallion pipeline)"
git remote add origin "$1"
git push -u origin main
