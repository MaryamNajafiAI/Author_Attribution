# Inference worker (RabbitMQ RPC, see src/app.py). Build after training: the image
# expects the trained model and vocabulary under models/ and data/.
FROM python:3.9-slim
WORKDIR /home
COPY requirements.txt ./
RUN pip install --no-cache-dir -r requirements.txt
COPY src ./src/
COPY data ./data/
COPY models ./models/
CMD ["python", "./src/app.py"]
