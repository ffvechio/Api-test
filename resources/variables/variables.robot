*** Variables ***
# ── ServeRest API ─────────────────────────────────────────────────────────
# BASE_URL pode ser sobrescrito pela variável de ambiente BASE_URL.
# Para usar o mock local: export BASE_URL=http://localhost:8000
${BASE_URL}             %{BASE_URL=https://serverest.dev}
${USUARIOS_ENDPOINT}    /usuarios
${PRODUTOS_ENDPOINT}    /produtos
${LOGIN_ENDPOINT}       /login

# ── JSONPlaceholder API (PATCH tests) ─────────────────────────────────────
# Para usar o mock local: export PATCH_BASE_URL=http://localhost:8000
${PATCH_BASE_URL}       %{PATCH_BASE_URL=https://jsonplaceholder.typicode.com}
${POSTS_ENDPOINT}       /posts

# ── HTTP Config ─────────────────────────────────────────────────────────────
${TIMEOUT}              30
${CONTENT_TYPE}         application/json

# ── Admin credentials (ServeRest default admin) ─────────────────────────────
${ADMIN_EMAIL}          fulano@qa.com
${ADMIN_PASSWORD}       teste

# ── Test data defaults ───────────────────────────────────────────────────────
${PRECO_PADRAO}         ${99}
${QUANTIDADE_PADRAO}    ${10}
