const express = require('express');
const http = require('http');
const { Server } = require('socket.io');
const path = require('path');

const app = express();
const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: '*',
    methods: ['GET', 'POST']
  }
});

// Cabeceras CORS para peticiones HTTP (como el proxy IPTV)
app.use((req, res, next) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
  if (req.method === 'OPTIONS') return res.sendStatus(204);
  next();
});

// Sirve tu aplicación web si la subes en la misma carpeta
app.use(express.static(path.join(__dirname)));

app.get('/health', (req, res) => {
  res.json({ status: 'ok', message: 'Servidor de señalización CamStream Pro activo' });
});

// Proxy CORS para descargar listas M3U / Xtream desde IPTV Mini
app.get('/api/iptv-proxy', async (req, res) => {
  const targetUrl = req.query.url;
  if (!targetUrl || !/^https?:\/\//i.test(targetUrl)) {
    return res.status(400).send('URL inválida o faltante.');
  }

  try {
    const response = await fetch(targetUrl, {
      headers: {
        'User-Agent': 'CamStreamPro-IPTV/1.0'
      }
    });

    if (!response.ok) {
      return res.status(response.status).send(`Error del servidor IPTV: HTTP ${response.status}`);
    }

    const contentType = response.headers.get('content-type') || 'text/plain; charset=utf-8';
    res.setHeader('Content-Type', contentType);
    const body = await response.text();
    res.send(body);
  } catch (err) {
    res.status(502).send(`No se pudo conectar con el servidor IPTV: ${err.message}`);
  }
});

io.on('connection', (socket) => {
  console.log('Dispositivo conectado:', socket.id);

  // Unirse a una sala (por defecto "camstream-sala-1")
  socket.on('join-room', (roomId) => {
    const sala = roomId || 'camstream-sala-1';
    socket.join(sala);
    socket.to(sala).emit('peer-joined', { peerId: socket.id });
    console.log(`Dispositivo ${socket.id} entró en la sala: ${sala}`);
  });

  // Reenviar mensajes cifrados del Chat (E2EE)
  socket.on('chat-message', (data) => {
    const sala = data.roomId || 'camstream-sala-1';
    socket.to(sala).emit('chat-message', data);
  });

  // Reenviar señales WebRTC (Offer, Answer y candidatos ExpressTURN/ICE)
  socket.on('webrtc-offer', (data) => {
    const sala = data.roomId || 'camstream-sala-1';
    socket.to(sala).emit('webrtc-offer', data);
  });

  socket.on('webrtc-answer', (data) => {
    const sala = data.roomId || 'camstream-sala-1';
    socket.to(sala).emit('webrtc-answer', data);
  });

  socket.on('webrtc-ice-candidate', (data) => {
    const sala = data.roomId || 'camstream-sala-1';
    socket.to(sala).emit('webrtc-ice-candidate', data);
  });

  socket.on('disconnect', () => {
    console.log('Dispositivo desconectado:', socket.id);
    socket.broadcast.emit('peer-left', { peerId: socket.id });
  });
});

const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`Servidor CamStream Pro escuchando en el puerto ${PORT}`);
});