# 1. Use a Python base image
FROM python:3.13-slim

# Set working directory inside the container
WORKDIR /app

# 2. Copy the application files
COPY requirements.txt .
COPY app.py .

# 3. Install requirements
RUN pip install --no-cache-dir -r requirements.txt

# 4. Expose port 5000
EXPOSE 5000

# 5. Start the Python application
CMD ["python", "app.py"]
