# Areia Scout

App de vôlei de areia para duplas: scout de jogos e treinos, placar, placar na TV, torneios, eventos, caixa e apostas com fichas.

- `index.html`: o app inteiro (arquivo único). Publicado pelo GitHub Pages.
- `manifest.webmanifest`, `sw.js`, `icon-*.png`: instalação como app e funcionamento sem internet.
- `og.jpg`: imagem de prévia ao compartilhar o link (WhatsApp, Facebook etc.).
- `supabase/schema.sql`: tabelas e regras de acesso (RLS) do banco. Ainda não aplicado.

## Publicar
Settings > Pages > Deploy from a branch > `main` / `(root)`.

## Contato
suporte.areiascout@gmail.com

## Privacidade
Estatísticas só são vistas pela dupla e por técnicos que os jogadores autorizaram. Só resultados de torneios e o aviso "buscando dupla" são públicos.

## Ao comprar o domínio
Domínio atual: `https://areiascout.com.br/` (arquivo `CNAME`). Se mudar, atualize as tags `og:url`, `og:image` e `twitter:image` do `index.html`.
