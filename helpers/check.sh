#!/bin/bash

is_docker_installed() {
if [ -x "$(command -v docker)" ]; then
    echo "Docker est bien installé. Version : $(docker --version)"
else
    echo "Erreur : Docker n'est pas installé"
    exit 1
fi
}

is_docker_installed

echo "Format ..."
docker run --rm -v $(pwd):/workspace --entrypoint "" -w /workspace hashicorp/terraform:1.4.2 /bin/sh -c "terraform fmt -check -recursive -write=false -diff"

echo "Lancement de tflint ..."
docker run --rm -v $(pwd):/workspace --entrypoint "" -w /workspace ghcr.io/terraform-linters/tflint:v0.54.0 tflint --init -c .tflint.hcl && tflint --chdir=infrastructure-modules --recursive --minimum-failure-severity=warning -c $(pwd)/.tflint.hcl

echo "Lancement de trivy ..."
docker run --rm -v $(pwd):/workspace --entrypoint "" -w /workspace aquasec/trivy:0.56.2 trivy config --exit-code 1 --severity HIGH,CRITICAL /workspace