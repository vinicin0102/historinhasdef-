// Lista de cortes do feed. Para adicionar um vídeo, copie um bloco e troque os campos.
//   id      → o código do vídeo no YouTube (youtube.com/watch?v=ESTE_CODIGO ou youtube.com/shorts/ESTE_CODIGO)
//   inicio / fim → trecho em segundos (deixe sem "fim" para tocar até o final)
//   vertical → true para Shorts (formato em pé)
//   cat     → jesus | antigo | musica | valores
// Os vídeos tocam pelo player oficial do YouTube e continuam pertencendo aos canais originais.
window.VIDEOS = [
  { id: "NabNNfSo3N4", titulo: "Noé, construa um barcão!", canal: "3Palavrinhas", cat: "musica", vertical: true,
    licao: "Noé obedeceu a Deus mesmo quando ninguém entendia o porquê.", ref: "Gênesis 6" },
  { id: "FWxeaDqYAD4", titulo: "Com Cristo no barco", canal: "3Palavrinhas", cat: "jesus", inicio: 0, fim: 70,
    licao: "Com Jesus no barco, a gente não precisa ter medo da tempestade.", ref: "Marcos 4" },
  { id: "FckPoLMdYNQ", titulo: "Adão e Eva", canal: "Turminha do Criador", cat: "antigo", inicio: 0, fim: 75,
    licao: "Deus criou o mundo inteiro com carinho, e criou você também.", ref: "Gênesis 1–2" },
  { id: "faWTKE-PHLE", titulo: "Davi e Golias", canal: "Estúdio Biblinhas", cat: "antigo", vertical: true,
    licao: "Com Deus ao lado, até um menino pequeno pode ser muito corajoso.", ref: "1 Samuel 17" },
  { id: "C26dmGQ_6rI", titulo: "Jesus acalma a tempestade", canal: "Graça Kids · Midinho", cat: "jesus", inicio: 245, fim: 320,
    licao: "Jesus falou com o vento e o mar, e tudo ficou calmo.", ref: "Marcos 4:35-41" },
  { id: "RwTMpyN8eo8", titulo: "Cantarei para sempre", canal: "3Palavrinhas", cat: "musica", vertical: true,
    licao: "Cantar é um jeito alegre de agradecer a Deus.", ref: "Salmo 89" },
  { id: "UlAYRCZBz-0", titulo: "Jonas e a baleia", canal: "Turminha do Criador", cat: "antigo", inicio: 0, fim: 75,
    licao: "Deus dá uma nova chance para quem volta para perto dele.", ref: "Jonas 1–3" },
  { id: "25AIhzDrwKM", titulo: "O filho pródigo", canal: "Turminha do Criador", cat: "jesus", inicio: 0, fim: 75,
    licao: "O Pai sempre espera a gente de braços abertos.", ref: "Lucas 15:11-32" },
  { id: "AKwvPBmeQN4", titulo: "Guarde a Palavra no coração", canal: "Passaporte para o Céu", cat: "valores", vertical: true,
    licao: "Quando guardamos a Palavra de Deus, ela nos ajuda a fazer o que é certo.", ref: "Salmo 119:11" },
  { id: "7wANwfd3c38", titulo: "Moisés, o bebê na cesta", canal: "Minha Primeira Bíblia", cat: "antigo", inicio: 265, fim: 340,
    licao: "Deus cuidou do bebê Moisés, mesmo boiando no rio.", ref: "Êxodo 2" },
  { id: "Tdwy3BZe61s", titulo: "Pedro, Tiago e João no barquinho", canal: "3Palavrinhas", cat: "musica", inicio: 21, fim: 91,
    licao: "Jesus chamou pescadores para serem seus amigos.", ref: "Lucas 5:1-11" },
  { id: "YGAH-bqIveQ", titulo: "A ressurreição de Lázaro", canal: "Turminha do Criador", cat: "jesus", inicio: 71, fim: 146,
    licao: "Jesus chorou com seus amigos e trouxe Lázaro de volta à vida.", ref: "João 11" },
  { id: "UgeC7ERBIcE", titulo: "Viver com alegria", canal: "3Palavrinhas", cat: "valores", vertical: true,
    licao: "A alegria de Deus é para todos os dias, não só para os dias bons.", ref: "Filipenses 4:4" },
  { id: "bF3LuF5STEE", titulo: "Superbook: Noé", canal: "Superbook Brasil", cat: "antigo", inicio: 75, fim: 150,
    licao: "O arco-íris lembra que Deus sempre cumpre o que promete.", ref: "Gênesis 9:13" },
  { id: "zfP8VTTfwVk", titulo: "Jesus, o Leão de Judá", canal: "Turminha do Criador", cat: "musica", inicio: 0, fim: 75,
    licao: "Jesus é forte e corajoso como um leão, e cuida de nós.", ref: "Apocalipse 5:5" },
  { id: "4lxPnm7ZTQA", titulo: "Jesus está vivo! (Páscoa)", canal: "As Borboletas da Bíblia", cat: "jesus", vertical: true,
    licao: "Na Páscoa celebramos que Jesus venceu a morte.", ref: "Lucas 24" },
  { id: "8ZMUaBJcsxo", titulo: "O melhor presente", canal: "Smilingüido", cat: "valores", inicio: 23, fim: 98,
    licao: "Uma historinha da turma do Smilingüido para conversar em família.", ref: "" },
];
