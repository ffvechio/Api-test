.PHONY: help install test test-smoke test-usuarios test-produtos test-patch report clean

REPORTS_DIR   := reports
ROBOT_FLAGS   := --outputdir $(REPORTS_DIR) --output output.xml --loglevel INFO --consolecolors on

MOCK_PORT     := 8000
MOCK_URL      := http://localhost:$(MOCK_PORT)

help: ## Exibe esta ajuda
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | \
	  awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-18s\033[0m %s\n", $$1, $$2}'

install: ## Instala as dependências Python
	pip install -r requirements.txt

$(REPORTS_DIR):
	mkdir -p $(REPORTS_DIR)

test: $(REPORTS_DIR) ## Executa todos os testes
	python -m robot $(ROBOT_FLAGS) tests/

test-smoke: $(REPORTS_DIR) ## Executa apenas os testes marcados com 'smoke'
	python -m robot $(ROBOT_FLAGS) --include smoke tests/

test-usuarios: $(REPORTS_DIR) ## Executa apenas os testes de /usuarios
	python -m robot $(ROBOT_FLAGS) tests/usuarios_test.robot

test-produtos: $(REPORTS_DIR) ## Executa apenas os testes de /produtos
	python -m robot $(ROBOT_FLAGS) tests/produtos_test.robot

test-patch: $(REPORTS_DIR) ## Executa apenas os testes de PATCH
	python -m robot $(ROBOT_FLAGS) tests/patch_test.robot

report: ## Gera o relatório de métricas (dashboard.html) a partir do output.xml
	robotmetrics \
	  -I $(REPORTS_DIR) \
	  -O output.xml \
	  -M dashboard.html \
	  -t True \
	  -d True
	@echo "📊 Relatório gerado em $(REPORTS_DIR)/dashboard.html"

clean: ## Remove relatórios gerados
	rm -rf $(REPORTS_DIR)
	@echo "🧹 Diretório $(REPORTS_DIR) removido."

test-mock: $(REPORTS_DIR) ## Executa os testes contra o servidor mock local
	python mock/mock_server.py & echo $$! > /tmp/mock_server.pid; sleep 1
	BASE_URL=$(MOCK_URL) PATCH_BASE_URL=$(MOCK_URL) \
	  python -m robot $(ROBOT_FLAGS) tests/ ; STATUS=$$? ; \
	  kill $$(cat /tmp/mock_server.pid) 2>/dev/null ; exit $$STATUS

all: clean install test report ## Ciclo completo: limpa → instala → testa → relatório
