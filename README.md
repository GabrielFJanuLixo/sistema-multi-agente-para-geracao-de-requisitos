# sistema-multi-agente-para-geracao-de-requisitos


## Rodando com Docker (back + front)

Pré-requisito: Docker com Compose e o repositório do front clonado **ao lado** deste:

```
pasta/
├── back-end/    ← este repositório (contém o docker-compose.yml)
└── front-end/
```

```bash
cd back-end
cp .env.example .env     # preencha SECRET_KEY e GOOGLE_API_KEY
docker compose up --build
```

- Front-end: http://localhost:3000
- API (Swagger): http://localhost:8000/docs

Parar: `docker compose down` (os dados continuam no volume `dados`). Apagar também os dados: `docker compose down -v`.

| Peça | O que faz |
|---|---|
| `Dockerfile` (back) | Python 3.13, dependências via Poetry, roda `alembic upgrade head` e sobe o uvicorn na porta 8000, com usuário sem privilégios. |
| `../front-end/Dockerfile` | Build em múltiplas etapas; a imagem final só leva o servidor standalone do Next.js (porta 3000). |
| `docker-compose.yml` | Sobe os dois serviços, espera o back ficar saudável antes do front e guarda os bancos SQLite no volume `dados`. |

O navegador só fala com o front (`/api/*`); o front repassa ao back pelo nome do serviço (`BACKEND_URL=http://back:8000`), sem CORS.

### Criar um administrador (banco novo)

Num banco novo todo usuário cadastrado é comum. Para ter um admin (criar/editar agentes), cadastre-se
pela tela e promova o usuário (troque `SEU_USUARIO`):

```bash
docker compose exec back python -c "import sqlite3;c=sqlite3.connect('/data/database.db');c.execute(\"update users set role='ADMIN' where username='SEU_USUARIO'\");c.commit()"
```
