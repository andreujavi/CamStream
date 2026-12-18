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

// Sirve tu aplicación web si la subes en la misma carpeta
app.use(express.static(path.join(__dirname)));

app.get('/health', (req, res) => {
  res.json({ status: 'ok', message: 'Servidor de señalización CamStream Pro activo' });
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