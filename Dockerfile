FROM python:3.12-slim

WORKDIR /app

# Uniquement streamlit (pytest est inutile pour executer l'application)
RUN pip install --no-cache-dir "streamlit>=1.40"

# Uniquement le code de l'application (pas les tests)
COPY app.py conversions.py ./

EXPOSE 8501

CMD ["streamlit", "run", "app.py", \
     "--server.port=8501", \
     "--server.address=0.0.0.0", \
     "--server.headless=true"]
