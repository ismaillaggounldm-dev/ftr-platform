require('dotenv').config();

const path = require('path');
const fs = require('fs');
const express = require('express');
const cors = require('cors');
const helmet = require('helmet');
const rateLimit = require('express-rate-limit');

const authRoutes = require('./src/routes/auth');
const userRoutes = require('./src/routes/users');
const productRoutes = require('./src/routes/products');
const formRoutes = require('./src/routes/forms');
const fileRoutes = require('./src/routes/files');
const { ensureJsonFile } = require('./src/services/store');
const { initDefaultAdmin } = require('./src/middleware/auth');
const { syncInitialProducts } = require('./src/services/productService');
const { DATA_DIR, GENERATED_DIR, UPLOADS_DIR, TEMPLATES_DIR, PUBLIC_DIR, SEED_DATA_DIR, SEED_TEMPLATES_DIR, IS_NETLIFY } = require('./src/config/paths');

const app = express();
const PORT = process.env.PORT || 3000;
const HOST = process.env.HOST || '127.0.0.1';

function copyFolderContentIfMissing(sourceDir, targetDir) {
  if (!fs.existsSync(sourceDir)) {
    return;
  }

  fs.mkdirSync(targetDir, { recursive: true });
  for (const item of fs.readdirSync(sourceDir, { withFileTypes: true })) {
    const sourcePath = path.join(sourceDir, item.name);
    const targetPath = path.join(targetDir, item.name);
    if (item.isDirectory()) {
      copyFolderContentIfMissing(sourcePath, targetPath);
    } else if (!fs.existsSync(targetPath)) {
      fs.copyFileSync(sourcePath, targetPath);
    }
  }
}

function seedNetlifyRuntimeFiles() {
  if (!IS_NETLIFY) {
    return;
  }

  copyFolderContentIfMissing(SEED_DATA_DIR, DATA_DIR);
  copyFolderContentIfMissing(SEED_TEMPLATES_DIR, TEMPLATES_DIR);
}

seedNetlifyRuntimeFiles();

const requiredFolders = [DATA_DIR, GENERATED_DIR, UPLOADS_DIR, TEMPLATES_DIR, PUBLIC_DIR];
for (const folder of requiredFolders) {
  fs.mkdirSync(folder, { recursive: true });
}

ensureJsonFile('users.json', []);
ensureJsonFile('forms.json', []);
ensureJsonFile('audit.json', []);
ensureJsonFile('versions.json', []);
ensureJsonFile('products.json', []);
ensureJsonFile('login_logs.json', []);

initDefaultAdmin();
syncInitialProducts();

app.disable('x-powered-by');
app.use(helmet({ contentSecurityPolicy: false }));
app.use(cors());
app.use(express.json({ limit: '5mb' }));
app.use(express.urlencoded({ extended: true, limit: '5mb' }));

app.use('/api/', rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 500,
  standardHeaders: true,
  legacyHeaders: false
}));

app.use('/generated', express.static(GENERATED_DIR));
app.use(express.static(PUBLIC_DIR));

app.use('/api/auth', authRoutes);
app.use('/api/users', userRoutes);
app.use('/api/products', productRoutes);
app.use('/api/forms', formRoutes);
app.use('/api/files', fileRoutes);

const adminLoginPath = `/${String(process.env.ADMIN_LOGIN_PATH || 'ldmimportation').replace(/^\/+/, '')}`;
app.get(adminLoginPath, (req, res) => {
  res.sendFile(path.join(PUBLIC_DIR, 'index.html'));
});

app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', app: 'ftr-platform', mode: 'local-desktop' });
});

app.get('*', (req, res) => {
  res.sendFile(path.join(PUBLIC_DIR, 'index.html'));
});

if (require.main === module) {
  app.listen(PORT, HOST, () => {
    console.log(`FTR platform running on http://${HOST}:${PORT}`);
    console.log(`Data directory: ${DATA_DIR}`);
    console.log(`Templates directory: ${TEMPLATES_DIR}`);
    console.log(`Generated directory: ${GENERATED_DIR}`);
  });
}

module.exports = app;
