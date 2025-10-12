FROM python:3.8-alpine

USER root

WORKDIR /app

COPY /src /app/src/

COPY ./requirements.txt /app

RUN pip3 install --upgrade pip

RUN pip3 install -r /app/requirements.txt

USER 1001

ENTRYPOINT ["python3", "/app/src/app.py"]
