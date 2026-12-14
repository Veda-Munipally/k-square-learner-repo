# Day 1 start: this works on a laptop, but it is not ready for production.
# Today's task is to find what is wrong with it and fix it.
FROM python:3.12

WORKDIR /app
COPY . .
RUN pip install -r requirements.txt
# Stage 1: Install Python dependencies
FROM python:3.12-slim AS build

WORKDIR /build

COPY requirements.txt .

RUN pip install --no-cache-dir --prefix=/install -r requirements.txt


# Stage 2: Create the smaller runtime image
FROM python:3.12-slim

WORKDIR /app

# Copy installed dependencies from the build stage
COPY --from=build /install /usr/local

# Copy only application code and required scripts
COPY app ./app
COPY scripts ./scripts

# Create a regular user and use it to run the app
RUN useradd --create-home appuser

USER appuser

# Application listens on port 8000
EXPOSE 8000

# Check whether the application is responding
HEALTHCHECK --interval=30s --timeout=3s \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:8000/health', timeout=2)" || exit 1

# Start the application
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
