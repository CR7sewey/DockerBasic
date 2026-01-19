# Imagem builder - a partir desta imagem - imagem do uv
FROM ghcr.io/astral-sh/uv:0.9.17-trixie-slim AS builder 

# Quando buildar a imagem faz este echo!
RUN echo "Hello World"

# Quando buildar a imagem faz este echo! #cache
RUN echo "Hello World 2" 

