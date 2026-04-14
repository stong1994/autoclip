# Render Deployment

This repository can be deployed to Render with the included `render.yaml`.

## Architecture

- One Render `web` service runs both FastAPI and the Celery worker in the same container.
- One Render `keyvalue` service provides Redis.
- One persistent disk is mounted at `/app/data` for SQLite and generated project files.

This single-service layout is intentional. The current codebase stores project data, clips, and the SQLite database on the local filesystem, so splitting the API and Celery worker into separate Render services would break shared access to `data/`.

## Deploy

1. Push this repository to GitHub.
2. In Render, create a new Blueprint and select this repository.
3. Confirm the services defined in `render.yaml`.
4. Set `API_DASHSCOPE_API_KEY` when Render prompts for unsynced environment variables.
5. Deploy the Blueprint.

After the deploy finishes:

- The app UI is served from the same Render web service root URL.
- The API remains available under `/api/v1`.
- Health checks use `/api/v1/health/`.

## Notes

- The frontend now uses `VITE_API_BASE_URL` only when explicitly provided. In production it defaults to `/api/v1`, which works when the frontend is served by FastAPI.
- Browser-cookie downloads are not a good fit for container deployments. Features that depend on reading local Chrome or Safari cookies will fail unless you add an alternate cookie import flow such as `cookies.txt`.
- Persistent disks on Render are tied to a single service instance, so this setup should stay on a single web service unless storage is refactored to shared external services.
