"""
Servidor mock local que simula os endpoints testados neste projeto.

Simula:
  - ServeRest (/login, /usuarios, /produtos)
  - JSONPlaceholder (/posts)

Uso:
  python mock/mock_server.py
  BASE_URL=http://localhost:8000  PATCH_BASE_URL=http://localhost:8000  make test

Porta padrão: 8000 (configurável via variável de ambiente PORT)
"""

import os
import uuid
import time
from flask import Flask, request, jsonify

app = Flask(__name__)

# ── Armazenamento in-memory ───────────────────────────────────────────────────

_usuarios: dict[str, dict] = {}
_produtos: dict[str, dict] = {}
_tokens: dict[str, str] = {}   # token -> user_email

_POSTS = {
    1: {"userId": 1, "id": 1, "title": "sunt aut facere repellat", "body": "quia et suscipit"},
    2: {"userId": 1, "id": 2, "title": "qui est esse", "body": "est rerum tempore vitae"},
}

# ── Helpers ──────────────────────────────────────────────────────────────────

def _gen_id() -> str:
    return str(uuid.uuid4())[:16]

def _bearer_token(email: str) -> str:
    token = f"Bearer mock-token-{uuid.uuid4().hex[:12]}"
    _tokens[token] = email
    return token

def _is_admin_token(token: str) -> bool:
    email = _tokens.get(token)
    if not email:
        return False
    for u in _usuarios.values():
        if u["email"] == email and u.get("administrador") == "true":
            return True
    return False

def _require_admin(req):
    auth = req.headers.get("Authorization", "")
    if not _is_admin_token(auth):
        return jsonify({"message": "Token de acesso ausente, inválido, expirado ou usuário do token não existe mais"}), 401
    return None

# ── /login ───────────────────────────────────────────────────────────────────

@app.post("/login")
def login():
    data = request.get_json(force=True)
    email = data.get("email", "")
    password = data.get("password", "")
    for u in _usuarios.values():
        if u["email"] == email and u["password"] == password:
            token = _bearer_token(email)
            return jsonify({"authorization": token, "message": "Login realizado com sucesso"})
    return jsonify({"message": "Email e/ou senha inválidos"}), 401

# ── /usuarios ────────────────────────────────────────────────────────────────

@app.post("/usuarios")
def create_usuario():
    data = request.get_json(force=True)
    email = data.get("email", "")
    if any(u["email"] == email for u in _usuarios.values()):
        return jsonify({"message": "Este email já está sendo usado"}), 400
    uid = _gen_id()
    _usuarios[uid] = {**data, "_id": uid}
    return jsonify({"message": "Cadastro realizado com sucesso", "_id": uid}), 201

@app.get("/usuarios")
def list_usuarios():
    result = list(_usuarios.values())
    return jsonify({"quantidade": len(result), "usuarios": result})

@app.get("/usuarios/<uid>")
def get_usuario(uid):
    u = _usuarios.get(uid)
    if not u:
        return jsonify({"message": "Usuário não encontrado"}), 400
    return jsonify(u)

@app.put("/usuarios/<uid>")
def update_usuario(uid):
    data = request.get_json(force=True)
    email = data.get("email", "")
    conflict = [u for k, u in _usuarios.items() if u["email"] == email and k != uid]
    if conflict:
        return jsonify({"message": "Este email já está sendo usado"}), 400
    if uid in _usuarios:
        _usuarios[uid] = {**data, "_id": uid}
        return jsonify({"message": "Registro alterado com sucesso"})
    _usuarios[uid] = {**data, "_id": uid}
    return jsonify({"message": "Cadastro realizado com sucesso", "_id": uid}), 201

@app.delete("/usuarios/<uid>")
def delete_usuario(uid):
    _usuarios.pop(uid, None)
    return jsonify({"message": "Registro excluído com sucesso"})

# ── /produtos ────────────────────────────────────────────────────────────────

@app.post("/produtos")
def create_produto():
    err = _require_admin(request)
    if err:
        return err
    data = request.get_json(force=True)
    nome = data.get("nome", "")
    if any(p["nome"] == nome for p in _produtos.values()):
        return jsonify({"message": "Já existe produto com esse nome"}), 400
    pid = _gen_id()
    _produtos[pid] = {**data, "_id": pid}
    return jsonify({"message": "Cadastro realizado com sucesso", "_id": pid}), 201

@app.get("/produtos")
def list_produtos():
    result = list(_produtos.values())
    return jsonify({"quantidade": len(result), "produtos": result})

@app.get("/produtos/<pid>")
def get_produto(pid):
    p = _produtos.get(pid)
    if not p:
        return jsonify({"message": "Produto não encontrado"}), 400
    return jsonify(p)

@app.put("/produtos/<pid>")
def update_produto(pid):
    err = _require_admin(request)
    if err:
        return err
    data = request.get_json(force=True)
    nome = data.get("nome", "")
    conflict = [p for k, p in _produtos.items() if p["nome"] == nome and k != pid]
    if conflict:
        return jsonify({"message": "Já existe produto com esse nome"}), 400
    if pid in _produtos:
        _produtos[pid] = {**data, "_id": pid}
        return jsonify({"message": "Registro alterado com sucesso"})
    _produtos[pid] = {**data, "_id": pid}
    return jsonify({"message": "Cadastro realizado com sucesso", "_id": pid}), 201

@app.delete("/produtos/<pid>")
def delete_produto(pid):
    err = _require_admin(request)
    if err:
        return err
    _produtos.pop(pid, None)
    return jsonify({"message": "Registro excluído com sucesso"})

# ── /posts (JSONPlaceholder mock) ─────────────────────────────────────────────

@app.get("/posts/<int:pid>")
def get_post(pid):
    p = _POSTS.get(pid)
    if not p:
        return jsonify({}), 404
    return jsonify(p)

@app.route("/posts/<int:pid>", methods=["PATCH"])
def patch_post(pid):
    p = _POSTS.get(pid)
    if not p:
        return jsonify({}), 404
    data = request.get_json(force=True)
    merged = {**p, **data}
    _POSTS[pid] = merged
    return jsonify(merged)

# ── Entrypoint ────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    port = int(os.environ.get("PORT", 8000))
    print(f"🚀 Mock server iniciado em http://localhost:{port}")
    print("   Pressione Ctrl+C para parar.\n")
    app.run(host="0.0.0.0", port=port, debug=False)
