# Simple Python deployment for Cloud Run
FROM python:3.11-slim

WORKDIR /app

# Copy requirements and install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application code
COPY app ./app

# Run the simple main application
ENV PORT=8080
CMD exec uvicorn app.simple_main:app --host 0.0.0.0 --port ${PORT}