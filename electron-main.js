const { app, BrowserWindow, session } = require('electron');
const path = require('path');
const fs = require('fs');

// Evita la pantalla negra por incompatibilidad de GPU en algunos PCs con Windows
app.disableHardwareAcceleration();

function createWindow() {
  const win = new BrowserWindow({
    width: 1280,
    height: 760,
    minWidth: 800,
    minHeight: 600,
    title: 'CamStream Pro',
    backgroundColor: '#0f172a',
    autoHideMenuBar: true,
    webPreferences: {
      nodeIntegration: false,
      contextIsolation: true
    }
  });

  // Conceder automáticamente permisos de Cámara y Micrófono en PC
  session.defaultSession.setPermissionRequestHandler((webContents, permission, callback) => {
    const allowed = ['media', 'mediaKeySystem', 'audioCapture', 'videoCapture'];
    callback(allowed.includes(permission));
  });

  // Buscar index.html en la raíz o en www/
  const rootIndex = path.join(__dirname, 'index.html');
  const wwwIndex = path.join(__dirname, 'www', 'index.html');
  const targetFile = fs.existsSync(rootIndex) ? rootIndex : (fs.existsSync(wwwIndex) ? wwwIndex : null);

  if (targetFile) {
    win.loadFile(targetFile).catch((err) => {
      win.loadURL(`data:text/html,<body style="background:#0f172a;color:#fff;font-family:sans-serif;padding:24px;"><h2>Error cargando index.html</h2><pre>${err.message}</pre></body>`);
    });
  } else {
    win.loadURL(`data:text/html,<body style="background:#0f172a;color:#fff;font-family:sans-serif;padding:24px;"><h2>No se encontró index.html</h2><p>Asegúrate de incluir <b>index.html</b> en <code>package.json</code> dentro de <code>build.files</code>.</p></body>`);
  }

  // Si falla la carga, abrir DevTools para ver el motivo exacto
  win.webContents.on('did-fail-load', (event, errorCode, errorDescription) => {
    console.error('Fallo al cargar:', errorCode, errorDescription);
    win.webContents.openDevTools();
  });

  // Permitir abrir/cerrar consola con F12
  win.webContents.on('before-input-event', (event, input) => {
    if (input.key === 'F12') {
      win.webContents.toggleDevTools();
      event.preventDefault();
    }
  });
}

app.whenReady().then(() => {
  createWindow();

  app.on('activate', () => {
    if (BrowserWindow.getAllWindows().length === 0) createWindow();
  });
});

app.on('window-all-closed', () => {
  if (process.platform !== 'darwin') app.quit();
});