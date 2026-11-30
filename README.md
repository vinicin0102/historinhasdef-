# Historinhas da Fé

Historinhas e músicas bíblicas em vídeos curtinhos, num feed vertical estilo Reels, para crianças de 3 a 8 anos.

- `index.html`: página de vendas
- `app/`: o app (feed com swipe, categorias, curtir/guardar, lição e limite de tempo de tela)
- `app/videos.js`: a lista de vídeos e cortes. Para adicionar um vídeo, copie um bloco e troque o código do YouTube e os segundos de início e fim.

## Rodar no computador

O player do YouTube não funciona abrindo o arquivo direto (`file://`), então use o servidor local:

```powershell
powershell -ExecutionPolicy Bypass -File server.ps1
```

Depois abra http://localhost:5173 (página de vendas) e http://localhost:5173/app/ (app).

## Antes de cobrar

Os vídeos atuais são de canais do YouTube, tocados pelo player oficial. As regras do YouTube não permitem cobrar pelo acesso a esses vídeos. Para vender assinatura, troque por conteúdo próprio ou licenciado com autorização dos canais.

## O que falta preencher na página de vendas

Procure por colchetes no `index.html`: `[SEU PREÇO]`, `[GARANTIA OU PERÍODO DE TESTE]`, `[SUA POLÍTICA DE CANCELAMENTO]`, `[CONTATO]`, `[CNPJ]` e o link do botão "Assinar agora".
