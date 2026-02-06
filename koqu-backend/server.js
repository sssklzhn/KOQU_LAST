const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const multer = require('multer');
const path = require('path');
const busboy = require('busboy');
const fs = require('fs');
require('dotenv').config();

const app = express();

const corsOptions = {
  origin: function (origin, callback) {
    const allowedOrigins = [
      'http://localhost',
      'http://127.0.0.1',
      'http://172.20.10.2',// 192.168.1.67
      /^http:\/\/192\.168\.1\.\d+:\d+$/, 
      /^http:\/\/localhost:\d+$/, 
      /^http:\/\/127\.0\.0\.1:\d+$/, 
      'http://localhost:3000',
      'http://localhost:5000',
      'http://localhost:8080',
      'http://localhost:8081',
      'http://localhost:5354',
      /^https?:\/\/[\w\-]+\.github\.io$/
    ];
    
    if (process.env.NODE_ENV === 'development') {
      return callback(null, true);
    }
    
    if (!origin) {
      return callback(null, true);
    }
    
    if (allowedOrigins.some(pattern => {
      if (typeof pattern === 'string') {
        return origin.startsWith(pattern);
      }
      return pattern.test(origin);
    })) {
      callback(null, true);
    } else {
      console.log('CORS отклонен для origin:', origin);
      callback(new Error('CORS рұқсат етілмеген'));
    }
  },
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS', 'HEAD', 'PATCH'],
  allowedHeaders: [
    'Content-Type', 
    'Authorization', 
    'X-Requested-With', 
    'Accept',
    'Range', // Важно для PDF загрузки по частям
    'Origin',
    'Access-Control-Request-Method',
    'Access-Control-Request-Headers'
  ],
  exposedHeaders: [
    'Content-Range', 
    'Accept-Ranges', 
    'Content-Length',
    'Content-Disposition'
  ],
  credentials: true,
  optionsSuccessStatus: 200,
  preflightContinue: false,
  maxAge: 86400 // Кешировать preflight на 24 часа
};

app.use(cors(corsOptions));
app.options('*', cors(corsOptions)); // Preflight requests

app.use(express.json({ limit: '50mb' }));
app.use(express.urlencoded({ extended: true, limit: '50mb' }));

// Middleware для логов
app.use((req, res, next) => {
  const timestamp = new Date().toISOString();
  console.log(`[${timestamp}] ${req.method} ${req.url}`);
  console.log('  Origin:', req.headers.origin);
  console.log('  User-Agent:', req.headers['user-agent']);
  console.log('  Content-Type:', req.headers['content-type']);
  console.log('  Authorization:', req.headers['authorization'] ? 'да' : 'нет');
  next();
});

// Создаем папку uploads если её нет
const uploadsDir = path.join(__dirname, 'uploads');
if (!fs.existsSync(uploadsDir)) {
  fs.mkdirSync(uploadsDir, { recursive: true });
  console.log('📁 Папка uploads создана:', uploadsDir);
  
  // Создаем тестовые файлы если папка пустая
  const testFiles = [
    { name: 'gashyqtar.pdf', content: 'Тестовый PDF файл: Ғашықтар' },
    { name: 'abayjoly.pdf', content: 'Тестовый PDF файл: Абай жолы' },
    { name: 'abay_poetry.pdf', content: 'Тестовый PDF файл: Абайдың поэтикалық әлемі' },
    { name: 'gashyqtar_cover.jpg', content: 'Тестовая обложка' },
    { name: 'abayjoly_cover.jpg', content: 'Тестовая обложка' },
    { name: 'abay_poetry_cover.jpg', content: 'Тестовая обложка' }
  ];
  
  testFiles.forEach(file => {
    const filePath = path.join(uploadsDir, file.name);
    fs.writeFileSync(filePath, file.content);
    console.log(`📄 Создан тестовый файл: ${file.name}`);
  });
}

// Проверяем существующие файлы
console.log('📂 Содержимое папки uploads:');
if (fs.existsSync(uploadsDir)) {
  const files = fs.readdirSync(uploadsDir);
  console.log(`Найдено ${files.length} файлов:`, files);
}

// УЛУЧШЕННАЯ ОБРАБОТКА СТАТИЧЕСКИХ ФАЙЛОВ
app.use('/uploads', (req, res, next) => {
  const filePath = req.path;
  const fullPath = path.join(uploadsDir, filePath);
  
  // Устанавливаем CORS заголовки для всех файлов
  res.header('Access-Control-Allow-Origin', req.headers.origin || '*');
  res.header('Access-Control-Allow-Methods', 'GET, HEAD, OPTIONS');
  res.header('Access-Control-Allow-Headers', 'Origin, X-Requested-With, Content-Type, Accept, Range');
  res.header('Access-Control-Expose-Headers', 'Content-Length, Content-Range, Content-Disposition');
  res.header('Access-Control-Allow-Credentials', 'true');
  
  // Для PDF файлов добавляем специальные заголовки
  if (filePath.endsWith('.pdf')) {
    res.header('Content-Type', 'application/pdf');
    res.header('Accept-Ranges', 'bytes');
    res.header('Cache-Control', 'public, max-age=3600');
    
    console.log(`📄 Запрос PDF: ${filePath}`);
    
    if (!fs.existsSync(fullPath)) {
      console.log(`❌ PDF не найден: ${filePath}`);
      console.log(`   Полный путь: ${fullPath}`);
      console.log(`   Доступные PDF файлы:`, 
        fs.readdirSync(uploadsDir).filter(f => f.endsWith('.pdf'))
      );
      
      // Пробуем найти альтернативное имя
      if (filePath.includes('abaijoly.pdf')) {
        const altPath = path.join(uploadsDir, 'abayjoly.pdf');
        if (fs.existsSync(altPath)) {
          console.log(`🔄 Найден альтернативный файл: abayjoly.pdf`);
          req.url = req.url.replace('abaijoly.pdf', 'abayjoly.pdf');
        }
      }
    }
  }
  
  // Для изображений
  if (filePath.match(/\.(jpg|jpeg|png|gif)$/)) {
    res.header('Content-Type', `image/${filePath.split('.').pop()}`);
    res.header('Cache-Control', 'public, max-age=86400');
    
    if (!fs.existsSync(fullPath)) {
      console.log(`🖼️ Изображение не найдено: ${filePath}`);
      // Можно вернуть заглушку или 404
    }
  }
  
  next();
}, express.static(uploadsDir, {
  setHeaders: (res, filePath) => {
    // Дополнительные заголовки для статических файлов
    const fileSize = fs.statSync(filePath).size;
    res.setHeader('Content-Length', fileSize);
    res.setHeader('Last-Modified', fs.statSync(filePath).mtime.toUTCString());
  }
}));

// Проверка доступности файлов
app.get('/api/check-files', (req, res) => {
  try {
    const files = fs.readdirSync(uploadsDir);
    const pdfFiles = files.filter(f => f.endsWith('.pdf'));
    const imageFiles = files.filter(f => f.match(/\.(jpg|jpeg|png|gif)$/));
    
    const fileInfo = pdfFiles.map(filename => {
      const filePath = path.join(uploadsDir, filename);
      const stats = fs.statSync(filePath);
      const url = `http://${req.headers.host || 'localhost:5000'}/uploads/${filename}`;
      
      return {
        filename,
        size: `${(stats.size / 1024).toFixed(2)} KB`,
        createdAt: stats.birthtime,
        url: url,
        accessible: true
      };
    });
    
    res.json({
      success: true,
      message: `Найдено ${pdfFiles.length} PDF файлов и ${imageFiles.length} изображений`,
      server: req.headers.host,
      uploadsPath: uploadsDir,
      pdfFiles: fileInfo,
      allFiles: files,
      testUrls: {
        gashyqtar: `http://${req.headers.host || 'localhost:5000'}/uploads/gashyqtar.pdf`,
        abayjoly: `http://${req.headers.host || 'localhost:5000'}/uploads/abayjoly.pdf`,
        abay_poetry: `http://${req.headers.host || 'localhost:5000'}/uploads/abay_poetry.pdf`
      }
    });
  } catch (error) {
    res.status(500).json({
      error: 'Ошибка чтения папки uploads',
      message: error.message,
      uploadsPath: uploadsDir,
      exists: fs.existsSync(uploadsDir)
    });
  }
});

// Подключение к MongoDB
const mongoURI = process.env.MONGODB_URI || 'mongodb://localhost:27017/koqu_db';
mongoose.connect(mongoURI, {
  useNewUrlParser: true,
  useUnifiedTopology: true,
  serverSelectionTimeoutMS: 5000,
  socketTimeoutMS: 45000,
})
.then(() => {
  console.log('✅ MongoDB connected successfully');
  console.log('📊 Database:', mongoose.connection.name);
})
.catch(err => {
  console.log('❌ MongoDB connection error:', err.message);
  console.log('   URI:', mongoURI);
});

// Схемы MongoDB
// const userSchema = new mongoose.Schema({
//   name: { type: String, required: true },
//   email: { type: String, required: true, unique: true, lowercase: true },
//   password: { type: String, required: true },
//   role: { type: String, default: 'user', enum: ['user', 'admin'] },
//   readingProgress: [{
//     bookId: { type: String, required: true },
//     lastPage: { type: Number, default: 0, min: 0 },
//     lastRead: { type: Date, default: Date.now }
//   }],
//   createdAt: { type: Date, default: Date.now },
//   updatedAt: { type: Date, default: Date.now }
// });
const userSchema = new mongoose.Schema({
  name: { type: String, required: true },
  email: { type: String, required: true, unique: true, lowercase: true },
  password: { type: String, required: true },
  role: { type: String, default: 'user', enum: ['user', 'admin'] },
  readingProgress: [{
    bookId: { type: mongoose.Schema.Types.ObjectId, ref: 'Book', required: true },
    lastPage: { type: Number, default: 0, min: 0 },
    lastRead: { type: Date, default: Date.now },
    startedAt: { type: Date, default: Date.now }
  }],
  createdAt: { type: Date, default: Date.now },
  updatedAt: { type: Date, default: Date.now }
});

const bookSchema = new mongoose.Schema({
  title: { type: String, required: true, trim: true },
  author: { type: String, required: true, trim: true },
  description: { type: String, trim: true },
  genre: { type: String, required: true, trim: true },
  coverImage: { type: String, trim: true },
  bookFile: { type: String, required: true, trim: true },
  fileType: { type: String, default: 'pdf', enum: ['pdf', 'epub'] },
  pages: { type: Number, min: 1 },
  language: { type: String, default: 'kz', enum: ['kz', 'ru', 'en'] },
  addedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  createdAt: { type: Date, default: Date.now },
  updatedAt: { type: Date, default: Date.now }
});

// Индексы для быстрого поиска
bookSchema.index({ title: 'text', author: 'text', description: 'text' });
bookSchema.index({ genre: 1 });
userSchema.index({ email: 1 }, { unique: true });

const User = mongoose.model('User', userSchema);
const Book = mongoose.model('Book', bookSchema);

// Настройка multer для загрузки файлов
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, uploadsDir);
  },
  filename: (req, file, cb) => {
    const originalName = path.parse(file.originalname).name;
    const extension = path.extname(file.originalname);
    const uniqueName = `${originalName}-${Date.now()}${extension}`;
    cb(null, uniqueName);
  }
});

const upload = multer({ 
  storage: storage,
  limits: { fileSize: 50 * 1024 * 1024 }, // 50MB
  fileFilter: (req, file, cb) => {
    const allowedTypes = /pdf|jpg|jpeg|png/;
    const extname = allowedTypes.test(path.extname(file.originalname).toLowerCase());
    const mimetype = allowedTypes.test(file.mimetype);
    
    if (mimetype && extname) {
      return cb(null, true);
    } else {
      cb(new Error('Тек PDF және сурет файлдары рұқсат етілген'));
    }
  }
});

const authenticate = (req, res, next) => {
  try {
    const authHeader = req.header('Authorization');
    let token;
    
    if (authHeader && authHeader.startsWith('Bearer ')) {
      token = authHeader.substring(7);
    } else {
      token = authHeader;
    }
    
    if (!token) {
      return res.status(401).json({ 
        success: false,
        error: 'Токен жоқ. Жүйеге кіріңіз.' 
      });
    }

    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'koqu_secret_key_2024');
    req.userId = decoded.userId;
    req.userRole = decoded.role;
    next();
  } catch (err) {
    console.log('Токен қатесі:', err.message);
    return res.status(401).json({ 
      success: false,
      error: 'Токен жарамсыз немесе мерзімі біткен' 
    });
  }
};

// Middleware для проверки администратора
const isAdmin = (req, res, next) => {
  if (req.userRole !== 'admin') {
    return res.status(403).json({ 
      success: false,
      error: 'Админ құқығы қажет' 
    });
  }
  next();
};

// ============== РОУТЫ ==============

// Проверка сервера
app.get('/api/health', (req, res) => {
  res.json({ 
    success: true,
    status: 'OK',
    message: 'KOqu сервері жұмыс істеп тұр',
    timestamp: new Date().toISOString(),
    server: 'Node.js + Express',
    version: '1.0.0',
    cors: 'enabled',
    uploads: `/uploads/ папкасында ${fs.readdirSync(uploadsDir).length} файл`,
    mongo: mongoose.connection.readyState === 1 ? 'connected' : 'disconnected'
  });
});

// Создание администратора (только для разработки)
app.post('/api/create-admin', async (req, res) => {
  try {
    const { name, email, password } = req.body;
    
    if (!name || !email || !password) {
      return res.status(400).json({ 
        success: false,
        error: 'Барлық өрістерді толтырыңыз' 
      });
    }
    
    const existingUser = await User.findOne({ email: email.toLowerCase() });
    if (existingUser) {
      return res.status(400).json({ 
        success: false,
        error: 'Бұл email тіркелген' 
      });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const admin = new User({
      name: name.trim(),
      email: email.toLowerCase().trim(),
      password: hashedPassword,
      role: 'admin'
    });

    await admin.save();
    
    const token = jwt.sign(
      { userId: admin._id, role: admin.role },
      process.env.JWT_SECRET || 'koqu_secret_key_2024',
      { expiresIn: '7d' }
    );
    
    res.status(201).json({ 
      success: true,
      message: 'Администратор сәтті құрылды',
      token,
      user: {
        id: admin._id,
        name: admin.name,
        email: admin.email,
        role: admin.role
      }
    });
  } catch (err) {
    console.error('Администратор құру қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Администратор құру кезінде қате' 
    });
  }
});

// Проверка авторизации
app.get('/api/check-auth', authenticate, async (req, res) => {
  try {
    const user = await User.findById(req.userId, '-password');
    if (!user) {
      return res.status(404).json({ 
        success: false,
        error: 'Пайдаланушы табылмады' 
      });
    }
    res.json({
      success: true,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role,
        readingProgress: user.readingProgress.length
      }
    });
  } catch (err) {
    console.error('Аутентификация қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Аутентификацияны тексеру кезінде қате' 
    });
  }
});
// server.js - добавьте этот маршрут после других маршрутов чтения

// Удаление прогресса чтения (для удаления книги из библиотеки)
app.delete('/api/reading-progress/remove/:bookId', authenticate, async (req, res) => {
  try {
    const { bookId } = req.params;
    const user = await User.findById(req.userId);
    
    if (!user) {
      return res.status(404).json({ 
        success: false,
        error: 'Пайдаланушы табылмады' 
      });
    }
    
    // Удаляем прогресс для этой книги
    const initialLength = user.readingProgress.length;
    user.readingProgress = user.readingProgress.filter(p => p.bookId.toString() !== bookId);
    
    // Проверяем, действительно ли что-то удалили
    if (user.readingProgress.length === initialLength) {
      // Если не нашли книгу, возможно она уже удалена
      return res.json({ 
        success: true,
        message: 'Кітап кітапханада жоқ',
        removed: false
      });
    }
    
    user.updatedAt = new Date();
    await user.save();
    
    res.json({ 
      success: true,
      message: 'Кітап кітапханадан алып тасталды',
      removed: true,
      remainingBooks: user.readingProgress.length
    });
  } catch (err) {
    console.error('Прогресті жою қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Прогресті жою кезінде қате' 
    });
  }
});

// // Получение полной библиотеки пользователя с деталями книг
// app.get('/api/user/library', authenticate, async (req, res) => {
//   try {
//     const user = await User.findById(req.userId, '-password').lean();
//     if (!user) {
//       return res.status(404).json({ 
//         success: false,
//         error: 'Пайдаланушы табылмады' 
//       });
//     }
    
//     const bookIds = user.readingProgress.map(p => p.bookId);
//     const readBooks = await Book.find({ _id: { $in: bookIds } })
//       .select('title author genre coverImage pages bookFile')
//       .lean();
    
//     // Создаем полную информацию о библиотеке
//     const library = user.readingProgress.map(progress => {
//       const book = readBooks.find(b => b._id.toString() === progress.bookId);
      
//       return {
//         bookId: progress.bookId,
//         bookTitle: book ? book.title : 'Кітап',
//         bookAuthor: book ? book.author : 'Автор белгісіз',
//         bookGenre: book ? book.genre : 'Әдебиет',
//         bookCover: book ? book.coverImage : null,
//         bookFile: book ? book.bookFile : null,
//         lastPage: progress.lastPage,
//         totalPages: book ? book.pages : 1,
//         lastRead: progress.lastRead,
//         isFinished: book ? progress.lastPage >= (book.pages || 1) : false
//       };
//     });
    
//     // Рассчитываем статистику
//     const stats = {
//       totalBooks: library.length,
//       currentlyReading: library.filter(b => b.lastPage > 0 && !b.isFinished).length,
//       finishedBooks: library.filter(b => b.isFinished).length,
//       wantToRead: library.filter(b => b.lastPage === 0).length,
//       totalPagesRead: library.reduce((sum, b) => sum + b.lastPage, 0)
//     };
    
//     res.json({
//       success: true,
//       library: library,
//       stats: stats,
//       user: {
//         id: user._id,
//         name: user.name,
//         email: user.email
//       }
//     });
//   } catch (err) {
//     console.error('Кітапхананы алу қатесі:', err);
//     res.status(500).json({ 
//       success: false,
//       error: 'Кітапхананы алу кезінде қате' 
//     });
//   }
// });
// Получение библиотеки пользователя с деталями книг
app.get('/api/user/library', authenticate, async (req, res) => {
  try {
    console.log('📚 Запрос библиотеки для пользователя:', req.userId);
    
    const user = await User.findById(req.userId)
      .populate({
        path: 'readingProgress.bookId',
        model: 'Book',
        select: 'title author genre coverImage pages bookFile fileType language createdAt addedBy'
      })
      .lean();
    
    if (!user) {
      return res.status(404).json({ 
        success: false,
        error: 'Пайдаланушы табылмады' 
      });
    }
    
    console.log('👤 Пользователь найден, прогресс:', user.readingProgress.length);
    
    // Формируем полную информацию о библиотеке
    const library = user.readingProgress.map(progress => {
      const book = progress.bookId;
      const lastPage = progress.lastPage || 0;
      const totalPages = book?.pages || 1;
      const isFinished = lastPage >= totalPages;
      
      return {
        bookId: progress.bookId._id,
        bookTitle: book?.title || 'Кітап',
        bookAuthor: book?.author || 'Автор белгісіз',
        bookGenre: book?.genre || 'Әдебиет',
        bookCover: book?.coverImage || null,
        bookFile: book?.bookFile || null,
        fileType: book?.fileType || 'pdf',
        pages: book?.pages || null,
        language: book?.language || 'kz',
        lastPage: lastPage,
        totalPages: totalPages,
        lastRead: progress.lastRead,
        startedAt: progress.startedAt,
        isFinished: isFinished,
        bookDetails: book || null
      };
    });
    
    console.log('📖 Библиотека сформирована:', library.length, 'книг');
    
    // Рассчитываем статистику
    const stats = {
      totalBooks: library.length,
      currentlyReading: library.filter(b => b.lastPage > 0 && !b.isFinished).length,
      finishedBooks: library.filter(b => b.isFinished).length,
      wantToRead: library.filter(b => b.lastPage === 0).length,
      totalPagesRead: library.reduce((sum, b) => sum + b.lastPage, 0)
    };
    
    // Сортируем по дате последнего чтения (новые сначала)
    library.sort((a, b) => new Date(b.lastRead) - new Date(a.lastRead));
    
    // Формируем ответ
    const response = {
      success: true,
      library: library,
      stats: stats,
      user: {
        id: user._id,
        name: user.name,
        email: user.email
      }
    };
    
    console.log('✅ Библиотека отправлена');
    
    res.json(response);
  } catch (err) {
    console.error('❌ Кітапхананы алу қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Кітапхананы алу кезінде қате: ' + err.message
    });
  }
});
// Регистрация
app.post('/api/register', async (req, res) => {
  try {
    const { name, email, password } = req.body;
    
    // Валидация
    if (!name || !email || !password) {
      return res.status(400).json({ 
        success: false,
        error: 'Барлық өрістерді толтырыңыз' 
      });
    }
    
    if (password.length < 6) {
      return res.status(400).json({ 
        success: false,
        error: 'Пароль 6 таңбадан кем болмауы керек' 
      });
    }
    
    const existingUser = await User.findOne({ email: email.toLowerCase() });
    if (existingUser) {
      return res.status(400).json({ 
        success: false,
        error: 'Бұл email тіркелген' 
      });
    }

    const hashedPassword = await bcrypt.hash(password, 10);
    const user = new User({
      name: name.trim(),
      email: email.toLowerCase().trim(),
      password: hashedPassword
    });

    await user.save();

    const token = jwt.sign(
      { userId: user._id, role: user.role },
      process.env.JWT_SECRET || 'koqu_secret_key_2024',
      { expiresIn: '7d' }
    );

    res.status(201).json({
      success: true,
      message: 'Тіркеу сәтті аяқталды',
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role
      }
    });
  } catch (err) {
    console.error('Тіркеу қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Тіркеу кезінде қате' 
    });
  }
});

// Вход
app.post('/api/login', async (req, res) => {
  try {
    console.log('Login attempt from:', req.headers.origin);
    
    const { email, password } = req.body;
    
    // Валидация
    if (!email || !password) {
      return res.status(400).json({ 
        success: false,
        error: 'Email және парольді енгізіңіз' 
      });
    }
    
    const user = await User.findOne({ email: email.toLowerCase() });
    if (!user) {
      return res.status(400).json({ 
        success: false,
        error: 'Қате email немесе пароль' 
      });
    }

    const validPassword = await bcrypt.compare(password, user.password);
    if (!validPassword) {
      return res.status(400).json({ 
        success: false,
        error: 'Қате email немесе пароль' 
      });
    }

    const token = jwt.sign(
      { userId: user._id, role: user.role },
      process.env.JWT_SECRET || 'koqu_secret_key_2024',
      { expiresIn: '7d' }
    );

    console.log('✅ Login successful for:', email);
    
    res.json({
      success: true,
      message: 'Кіру сәтті аяқталды',
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        role: user.role
      }
    });
  } catch (err) {
    console.error('Кіру қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Кіру кезінде қате' 
    });
  }
});

// Получение книг
app.get('/api/books', async (req, res) => {
  try {
    const { genre, search } = req.query;
    let query = {};

    if (genre && genre !== 'Барлығы') {
      query.genre = new RegExp(genre, 'i');
    }
    
    if (search && search.trim() !== '') {
      query.$or = [
        { title: { $regex: search, $options: 'i' } },
        { author: { $regex: search, $options: 'i' } },
        { description: { $regex: search, $options: 'i' } },
        { genre: { $regex: search, $options: 'i' } }
      ];
    }

    const books = await Book.find(query)
      .sort({ createdAt: -1 })
      .populate('addedBy', 'name email')
      .lean(); // lean() для лучшей производительности
    
    // Добавляем полные URL для файлов
    const baseUrl = `http://${req.headers.host || 'localhost:5000'}`;
    const booksWithUrls = books.map(book => ({
      ...book,
      coverImageUrl: book.coverImage ? `${baseUrl}/uploads/${book.coverImage}` : null,
      bookFileUrl: book.bookFile ? `${baseUrl}/uploads/${book.bookFile}` : null
    }));
    
    res.json({
      success: true,
      count: booksWithUrls.length,
      books: booksWithUrls
    });
  } catch (err) {
    console.error('Кітаптарды алу қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Кітаптарды алу кезінде қате' 
    });
  }
});

// Получение одной книги
app.get('/api/books/:id', async (req, res) => {
  try {
    const book = await Book.findById(req.params.id)
      .populate('addedBy', 'name email')
      .lean();
      
    if (!book) {
      return res.status(404).json({ 
        success: false,
        error: 'Кітап табылмады' 
      });
    }
    
    // Добавляем полные URL
    const baseUrl = `http://${req.headers.host || 'localhost:5000'}`;
    book.coverImageUrl = book.coverImage ? `${baseUrl}/uploads/${book.coverImage}` : null;
    book.bookFileUrl = book.bookFile ? `${baseUrl}/uploads/${book.bookFile}` : null;
    
    res.json({
      success: true,
      book: book
    });
  } catch (err) {
    console.error('Кітапты алу қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Кітапты алу кезінде қате' 
    });
  }
});

// Получение жанров
app.get('/api/genres', async (req, res) => {
  try {
    const genres = await Book.distinct('genre');
    const filteredGenres = genres.filter(g => g && g.trim() !== '');
    
    res.json({
      success: true,
      genres: ['Барлығы', ...filteredGenres.sort()]
    });
  } catch (err) {
    console.error('Жанрларды алу қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Жанрларды алу кезінде қате' 
    });
  }
});

// Прогресс чтения - сохранение
app.post('/api/reading-progress', authenticate, async (req, res) => {
  try {
    const { bookId, lastPage } = req.body;
    
    if (!bookId || lastPage === undefined || lastPage < 0) {
      return res.status(400).json({ 
        success: false,
        error: 'Кітап ID және бет нөмірін енгізіңіз' 
      });
    }
    
    const user = await User.findById(req.userId);
    if (!user) {
      return res.status(404).json({ 
        success: false,
        error: 'Пайдаланушы табылмады' 
      });
    }
    
    // Проверяем существует ли книга
    const bookExists = await Book.exists({ _id: bookId });
    if (!bookExists) {
      return res.status(404).json({ 
        success: false,
        error: 'Кітап табылмады' 
      });
    }
    
    const existingProgressIndex = user.readingProgress.findIndex(p => p.bookId === bookId);
    
    if (existingProgressIndex !== -1) {
      user.readingProgress[existingProgressIndex].lastPage = lastPage;
      user.readingProgress[existingProgressIndex].lastRead = new Date();
    } else {
      user.readingProgress.push({
        bookId,
        lastPage,
        lastRead: new Date()
      });
    }

    user.updatedAt = new Date();
    await user.save();
    
    res.json({ 
      success: true,
      message: 'Прогресс сақталды',
      lastPage,
      bookId,
      lastRead: new Date()
    });
  } catch (err) {
    console.error('Прогресті сақтау қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Прогресті сақтау кезінде қате' 
    });
  }
});

// Прогресс чтения - получение
app.get('/api/reading-progress/:bookId', authenticate, async (req, res) => {
  try {
    const user = await User.findById(req.userId);
    if (!user) {
      return res.status(404).json({ 
        success: false,
        error: 'Пайдаланушы табылмады' 
      });
    }
    
    const progress = user.readingProgress.find(p => p.bookId === req.params.bookId);
    
    res.json({ 
      success: true,
      lastPage: progress ? progress.lastPage : 0,
      lastRead: progress ? progress.lastRead : null,
      hasProgress: !!progress
    });
  } catch (err) {
    console.error('Прогресті алу қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Прогресті алу кезінде қате' 
    });
  }
});
// server.js - добавьте этот маршрут после других маршрутов чтения

// Удаление прогресса чтения (для удаления книги из библиотеки)
app.delete('/api/reading-progress/remove/:bookId', authenticate, async (req, res) => {
  try {
    const { bookId } = req.params;
    const user = await User.findById(req.userId);
    
    if (!user) {
      return res.status(404).json({ 
        success: false,
        error: 'Пайдаланушы табылмады' 
      });
    }
    
    // Удаляем прогресс для этой книги
    const initialLength = user.readingProgress.length;
    user.readingProgress = user.readingProgress.filter(p => p.bookId.toString() !== bookId);
    
    // Проверяем, действительно ли что-то удалили
    if (user.readingProgress.length === initialLength) {
      // Если не нашли книгу, возможно она уже удалена
      return res.json({ 
        success: true,
        message: 'Кітап кітапханада жоқ',
        removed: false
      });
    }
    
    user.updatedAt = new Date();
    await user.save();
    
    res.json({ 
      success: true,
      message: 'Кітап кітапханадан алып тасталды',
      removed: true,
      remainingBooks: user.readingProgress.length
    });
  } catch (err) {
    console.error('Прогресті жою қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Прогресті жою кезінде қате' 
    });
  }
});

// Получение полной библиотеки пользователя с деталями книг
app.get('/api/user/library', authenticate, async (req, res) => {
  try {
    const user = await User.findById(req.userId, '-password').lean();
    if (!user) {
      return res.status(404).json({ 
        success: false,
        error: 'Пайдаланушы табылмады' 
      });
    }
    
    const bookIds = user.readingProgress.map(p => p.bookId);
    const readBooks = await Book.find({ _id: { $in: bookIds } })
      .select('title author genre coverImage pages bookFile')
      .lean();
    
    // Создаем полную информацию о библиотеке
    const library = user.readingProgress.map(progress => {
      const book = readBooks.find(b => b._id.toString() === progress.bookId);
      
      return {
        bookId: progress.bookId,
        bookTitle: book ? book.title : 'Кітап',
        bookAuthor: book ? book.author : 'Автор белгісіз',
        bookGenre: book ? book.genre : 'Әдебиет',
        bookCover: book ? book.coverImage : null,
        bookFile: book ? book.bookFile : null,
        lastPage: progress.lastPage,
        totalPages: book ? book.pages : 1,
        lastRead: progress.lastRead,
        isFinished: book ? progress.lastPage >= (book.pages || 1) : false
      };
    });
    
    // Рассчитываем статистику
    const stats = {
      totalBooks: library.length,
      currentlyReading: library.filter(b => b.lastPage > 0 && !b.isFinished).length,
      finishedBooks: library.filter(b => b.isFinished).length,
      wantToRead: library.filter(b => b.lastPage === 0).length,
      totalPagesRead: library.reduce((sum, b) => sum + b.lastPage, 0)
    };
    
    res.json({
      success: true,
      library: library,
      stats: stats,
      user: {
        id: user._id,
        name: user.name,
        email: user.email
      }
    });
  } catch (err) {
    console.error('Кітапхананы алу қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Кітапхананы алу кезінде қате' 
    });
  }
});
// Профиль
app.get('/api/profile', authenticate, async (req, res) => {
  try {
    const user = await User.findById(req.userId, '-password').lean();
    if (!user) {
      return res.status(404).json({ 
        success: false,
        error: 'Пайдаланушы табылмады' 
      });
    }
    
    const bookIds = user.readingProgress.map(p => p.bookId);
    const readBooks = await Book.find({ _id: { $in: bookIds } })
      .select('title author genre coverImage pages')
      .lean();
    
    // Добавляем прогресс к каждой книге
    const booksWithProgress = readBooks.map(book => {
      const progress = user.readingProgress.find(p => p.bookId === book._id.toString());
      return {
        ...book,
        lastPage: progress ? progress.lastPage : 0,
        lastRead: progress ? progress.lastRead : null
      };
    });
    
    const readingStats = {
      totalBooksRead: user.readingProgress.length,
      currentlyReading: user.readingProgress.filter(p => p.lastPage > 0 && p.lastPage < 100).length,
      completedBooks: user.readingProgress.filter(p => p.lastPage >= 100).length,
      lastReadBooks: booksWithProgress
        .sort((a, b) => new Date(b.lastRead || 0) - new Date(a.lastRead || 0))
        .slice(0, 5)
    };
    
    res.json({
      success: true,
      user: {
        ...user,
        readingStats
      }
    });
  } catch (err) {
    console.error('Профильді алу қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Профильді алу кезінде қате' 
    });
  }
});

// ============== АДМИН РОУТЫ ==============

// Получение пользователей
app.get('/api/admin/users', authenticate, isAdmin, async (req, res) => {
  try {
    const users = await User.find({}, '-password')
      .sort({ createdAt: -1 })
      .lean();
    
    res.json({
      success: true,
      count: users.length,
      users: users
    });
  } catch (err) {
    console.error('Пайдаланушыларды алу қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Пайдаланушыларды алу кезінде қате' 
    });
  }
});

// Статистика
app.get('/api/admin/statistics', authenticate, isAdmin, async (req, res) => {
  try {
    const totalUsers = await User.countDocuments();
    const totalBooks = await Book.countDocuments();
    const totalAdmins = await User.countDocuments({ role: 'admin' });
    const booksByGenre = await Book.aggregate([
      { $group: { _id: '$genre', count: { $sum: 1 } } },
      { $sort: { count: -1 } }
    ]);
    
    const activeUsers = await User.aggregate([
      {
        $match: {
          'readingProgress.0': { $exists: true }
        }
      },
      {
        $project: {
          name: 1,
          email: 1,
          booksRead: { $size: '$readingProgress' }
        }
      },
      { $sort: { booksRead: -1 } },
      { $limit: 10 }
    ]);

    res.json({
      success: true,
      statistics: {
        totalUsers,
        totalBooks,
        totalAdmins,
        booksByGenre,
        activeUsers: activeUsers.length,
        topReaders: activeUsers
      }
    });
  } catch (err) {
    console.error('Статистиканы алу қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Статистиканы алу кезінде қате' 
    });
  }
});
app.post('/api/admin/books/web-upload', authenticate, isAdmin, (req, res) => {
  console.log('📚 Web book upload request received');
  
  try {
    const bb = busboy({
      headers: req.headers,
      limits: {
        fileSize: 100 * 1024 * 1024, 
      }
    });
    
    let bookData = {};
    let bookFileBuffer = null;
    let coverImageBuffer = null;
    let bookFilename = '';
    let coverFilename = '';
    let hasBookFile = false;
    let hasCoverImage = false;
    
    bb.on('field', (fieldname, val) => {
      console.log(`📝 Field [${fieldname}]: ${val}`);
      bookData[fieldname] = val;
    });
    
    bb.on('file', (fieldname, file, info) => {
      const { filename, encoding, mimeType } = info;
      console.log(`📁 File [${fieldname}]: ${filename}, type: ${mimeType}`);
      
      const chunks = [];
      file.on('data', (chunk) => {
        chunks.push(chunk);
      });
      
      file.on('end', () => {
        const buffer = Buffer.concat(chunks);
        
        if (fieldname === 'bookFile') {
          bookFileBuffer = buffer;
          bookFilename = filename || `book-${Date.now()}.pdf`;
          hasBookFile = true;
          console.log(`📄 Book file received: ${bookFilename}, size: ${buffer.length} bytes`);
        } else if (fieldname === 'coverImage') {
          coverImageBuffer = buffer;
          coverFilename = filename || `cover-${Date.now()}.jpg`;
          hasCoverImage = true;
          console.log(`🖼️ Cover image received: ${coverFilename}, size: ${buffer.length} bytes`);
        }
      });
      
      file.on('error', (err) => {
        console.error('File processing error:', err);
      });
    });
    
    bb.on('finish', async () => {
      try {
        console.log('📊 Form parsing finished, bookData:', bookData);
        
        // Валидация
        if (!bookData.title || !bookData.author || !bookData.genre) {
          return res.status(400).json({ 
            success: false,
            error: 'Міндетті өрістерді толтырыңыз (атауы, автор, жанр)' 
          });
        }
        
        if (!hasBookFile) {
          return res.status(400).json({ 
            success: false,
            error: 'PDF файл жүктеу керек' 
          });
        }
        
        // Сохраняем файл книги
        const safeBookFilename = bookFilename.replace(/[^a-zA-Z0-9._-]/g, '_');
        const bookFilePath = path.join(uploadsDir, safeBookFilename);
        fs.writeFileSync(bookFilePath, bookFileBuffer);
        console.log(`✅ Book file saved: ${bookFilePath}`);
        
        // Сохраняем обложку если есть
        let safeCoverFilename = null;
        if (hasCoverImage && coverImageBuffer) {
          const ext = path.extname(coverFilename) || '.jpg';
          safeCoverFilename = `cover_${Date.now()}${ext}`.replace(/[^a-zA-Z0-9._-]/g, '_');
          const coverPath = path.join(uploadsDir, safeCoverFilename);
          fs.writeFileSync(coverPath, coverImageBuffer);
          console.log(`✅ Cover image saved: ${coverPath}`);
        }
        
        // Создаем запись в базе данных
        const book = new Book({
          title: bookData.title.trim(),
          author: bookData.author.trim(),
          description: bookData.description ? bookData.description.trim() : '',
          genre: bookData.genre.trim(),
          pages: bookData.pages ? parseInt(bookData.pages) : null,
          language: bookData.language || 'kz',
          bookFile: safeBookFilename,
          fileType: safeBookFilename.toLowerCase().endsWith('.pdf') ? 'pdf' : 'epub',
          coverImage: safeCoverFilename,
          addedBy: req.userId
        });
        
        await book.save();
        
        console.log('✅ Book saved to database:', {
          id: book._id,
          title: book.title,
          file: book.bookFile
        });
        
        res.status(201).json({
          success: true,
          message: 'Кітап сәтті қосылды!',
          book: {
            id: book._id,
            title: book.title,
            author: book.author,
            bookFile: book.bookFile,
            coverImage: book.coverImage
          }
        });
        
      } catch (err) {
        console.error('❌ Error processing book data:', err);
        
        if (err.name === 'ValidationError') {
          return res.status(400).json({ 
            success: false,
            error: 'Валидация қатесі',
            details: err.errors 
          });
        }
        
        if (err.code === 11000) {
          return res.status(400).json({ 
            success: false,
            error: 'Бұл кітап бар болып тұр' 
          });
        }
        
        res.status(500).json({ 
          success: false,
          error: 'Кітап қосу кезінде қате: ' + err.message
        });
      }
    });
    
    bb.on('error', (err) => {
      console.error('❌ Busboy error:', err);
      res.status(400).json({ 
        success: false,
        error: 'Файл өңдеу қатесі: ' + err.message
      });
    });
    
    // Начинаем обработку данных
    req.pipe(bb);
    
  } catch (err) {
    console.error('❌ General error in web-upload:', err);
    res.status(500).json({ 
      success: false,
      error: 'Қате пайда болды: ' + err.message
    });
  }
});
// Загрузка книги для веб-версии (без загрузки файлов, только данные)
app.post('/api/admin/books/web', authenticate, isAdmin, async (req, res) => {
  try {
    console.log('📚 Web book upload request:', req.body);
    
    const { 
      title, 
      author, 
      description, 
      genre, 
      pages, 
      language, 
      bookFile, 
      coverImage 
    } = req.body;
    
    // Валидация
    if (!title || !author || !genre) {
      return res.status(400).json({ 
        success: false,
        error: 'Міндетті өрістерді толтырыңыз (атауы, автор, жанр)' 
      });
    }
    
    // Валидация URL файла книги
    if (!bookFile || !bookFile.startsWith('http')) {
      return res.status(400).json({ 
        success: false,
        error: 'Кітап файлының URL мекенжайын енгізіңіз' 
      });
    }
    
    // Извлекаем имя файла из URL
    const extractFilename = (url) => {
      try {
        const urlObj = new URL(url);
        return urlObj.pathname.split('/').pop();
      } catch {
        // Если URL невалидный, используем оригинальное имя
        return url.split('/').pop() || `book-${Date.now()}.pdf`;
      }
    };
    
    const bookFileName = extractFilename(bookFile);
    const coverFileName = coverImage ? extractFilename(coverImage) : null;
    
    // Проверяем существование файла на сервере
    const checkFileExists = (filename) => {
      const filePath = path.join(uploadsDir, filename);
      return fs.existsSync(filePath);
    };
    
    // Если файл не существует локально, можно скачать по URL (опционально)
    if (!checkFileExists(bookFileName)) {
      console.log(`⚠️ Файл книги не найден локально: ${bookFileName}`);
      console.log(`   URL: ${bookFile}`);
      
      // Здесь можно добавить логику скачивания файла по URL
      // Но для простоты просто предупреждаем
    }
    
    // Проверяем, существует ли уже такая книга
    const existingBook = await Book.findOne({ 
      title: title.trim(), 
      author: author.trim() 
    });
    
    if (existingBook) {
      return res.status(400).json({ 
        success: false,
        error: 'Бұл кітап бар болып тұр' 
      });
    }
    
    // Создаем книгу
    const bookData = {
      title: title.trim(),
      author: author.trim(),
      description: description ? description.trim() : '',
      genre: genre.trim(),
      pages: pages ? parseInt(pages) : null,
      language: language || 'kz',
      bookFile: bookFileName,
      fileType: bookFileName.toLowerCase().endsWith('.pdf') ? 'pdf' : 'epub',
      coverImage: coverFileName,
      addedBy: req.userId,
      createdAt: new Date(),
      updatedAt: new Date()
    };
    
    const book = new Book(bookData);
    await book.save();
    
    console.log('✅ Книга добавлена через веб-интерфейс:', {
      title: book.title,
      id: book._id,
      file: book.bookFile
    });
    
    res.status(201).json({
      success: true,
      message: 'Кітап сәтті қосылды!',
      book: {
        id: book._id,
        title: book.title,
        author: book.author,
        bookFile: book.bookFile,
        coverImage: book.coverImage
      }
    });
  } catch (err) {
    console.error('❌ Ошибка загрузки книги (web):', err.message);
    console.error('Stack:', err.stack);
    
    if (err.name === 'ValidationError') {
      return res.status(400).json({ 
        success: false,
        error: 'Валидация қатесі',
        details: err.errors 
      });
    }
    
    if (err.code === 11000) {
      return res.status(400).json({ 
        success: false,
        error: 'Бұл кітап бар болып тұр' 
      });
    }
    
    res.status(500).json({ 
      success: false,
      error: 'Кітап қосу кезінде қате: ' + err.message
    });
  }
});
// Добавление тестовых книг
app.post('/api/admin/sample-books', authenticate, isAdmin, async (req, res) => {
  try {
    const sampleBooks = [
      {
        title: 'Абай жолы',
        author: 'Мухтар Ауэзов',
        description: 'Абай Құнанбаевтың өмірі мен шығармашылығы туралы роман-эпопея',
        genre: 'Әдебиет',
        bookFile: 'abayjoly.pdf',
        pages: 284,
        language: 'kz',
        coverImage: 'abayjoly_cover.jpg'
      },
      {
        title: 'Абайдың поэтикалық әлемі',
        author: 'А.Б. Темірболат',
        description: 'Абайдың поэтикалық әлемі',
        genre: 'Әдебиет',
        bookFile: 'abay_poetry.pdf',
        pages: 190,
        language: 'kz',
        coverImage: 'abay_poetry_cover.jpg'
      },
      {
        title: 'Ғашықтар',
        author: 'Ілияс Есенберлин',
        description: 'Қазақ даласының табиғаты мен адамдардың өмірі туралы шығарма',
        genre: 'Әдебиет',
        bookFile: 'gashyqtar.pdf',
        pages: 280,
        language: 'kz',
        coverImage: 'gashyqtar_cover.jpg'
      },
    ];

    const addedBooks = [];
    const skippedBooks = [];
    
    for (const bookData of sampleBooks) {
      const existingBook = await Book.findOne({ 
        title: bookData.title, 
        author: bookData.author 
      });
      
      if (existingBook) {
        skippedBooks.push(bookData.title);
        continue;
      }
      
      const book = new Book({
        ...bookData,
        addedBy: req.userId
      });
      
      await book.save();
      addedBooks.push({
        title: book.title,
        id: book._id
      });
    }

    res.json({
      success: true,
      message: addedBooks.length > 0 ? 'Кітаптар сәтті қосылды' : 'Кітаптар бар болып тұр',
      added: addedBooks.length,
      skipped: skippedBooks.length,
      books: addedBooks,
      skippedTitles: skippedBooks
    });
  } catch (err) {
    console.error('Кітаптарды қосу қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Кітаптарды қосу кезінде қате' 
    });
  }
});
// Обновление книги
app.put('/api/admin/books/:id', authenticate, isAdmin, async (req, res) => {
  try {
    const { id } = req.params;
    const { title, author, description, genre, pages, language } = req.body;
    
    // Проверяем существование книги
    const book = await Book.findById(id);
    if (!book) {
      return res.status(404).json({ 
        success: false,
        error: 'Кітап табылмады' 
      });
    }
    
    // Обновляем поля
    if (title) book.title = title.trim();
    if (author) book.author = author.trim();
    if (description !== undefined) book.description = description.trim();
    if (genre) book.genre = genre.trim();
    if (pages) book.pages = parseInt(pages);
    if (language) book.language = language;
    book.updatedAt = new Date();
    
    await book.save();
    
    res.json({
      success: true,
      message: 'Кітап сәтті жаңартылды',
      book: {
        id: book._id,
        title: book.title,
        author: book.author,
        genre: book.genre
      }
    });
  } catch (err) {
    console.error('Кітап жаңарту қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Кітап жаңарту кезінде қате' 
    });
  }
});
// Удаление пользователя
app.delete('/api/admin/users/:userId', authenticate, isAdmin, async (req, res) => {
  try {
    const { userId } = req.params;
    
    // Нельзя удалить себя
    if (userId === req.userId) {
      return res.status(400).json({ 
        success: false,
        error: 'Өзіңізді өшіре алмайсыз' 
      });
    }
    
    // Проверяем существование пользователя
    const user = await User.findById(userId);
    if (!user) {
      return res.status(404).json({ 
        success: false,
        error: 'Пайдаланушы табылмады' 
      });
    }
    
    // Нельзя удалить администратора
    if (user.role === 'admin') {
      return res.status(403).json({ 
        success: false,
        error: 'Администраторды өшіруге рұқсат жоқ' 
      });
    }
    
    await User.findByIdAndDelete(userId);
    
    res.json({
      success: true,
      message: 'Пайдаланушы сәтті өшірілді',
      deletedUser: {
        id: user._id,
        name: user.name,
        email: user.email
      }
    });
  } catch (err) {
    console.error('Пайдаланушы өшіру қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Пайдаланушы өшіру кезінде қате' 
    });
  }
});
// Проверка существования файла
app.get('/api/check-file/:filename', async (req, res) => {
  try {
    const { filename } = req.params;
    const filePath = path.join(uploadsDir, filename);
    const exists = fs.existsSync(filePath);
    
    if (exists) {
      const stats = fs.statSync(filePath);
      const fileUrl = `http://${req.headers.host || 'localhost:5000'}/uploads/${filename}`;
      
      res.json({
        success: true,
        exists: true,
        filename: filename,
        size: stats.size,
        url: fileUrl,
        path: filePath
      });
    } else {
      // Проверяем альтернативные варианты имени файла
      const allFiles = fs.readdirSync(uploadsDir);
      const similarFiles = allFiles.filter(f => 
        f.toLowerCase().includes(filename.toLowerCase()) ||
        filename.toLowerCase().includes(f.toLowerCase())
      );
      
      res.json({
        success: true,
        exists: false,
        filename: filename,
        availableFiles: allFiles,
        similarFiles: similarFiles,
        uploadsDir: uploadsDir
      });
    }
  } catch (error) {
    res.status(500).json({
      success: false,
      error: error.message,
      filename: req.params.filename
    });
  }
});
// Загрузка новой книги (с файлами)
app.post('/api/admin/books', authenticate, isAdmin, upload.fields([
  { name: 'coverImage', maxCount: 1 },
  { name: 'bookFile', maxCount: 1 }
]), async (req, res) => {
  try {
    const { title, author, description, genre, pages, language } = req.body;
    
    if (!title || !author || !genre) {
      return res.status(400).json({ 
        success: false,
        error: 'Міндетті өрістерді толтырыңыз (атауы, автор, жанр)' 
      });
    }
    
    const bookData = {
      title: title.trim(),
      author: author.trim(),
      description: description ? description.trim() : '',
      genre: genre.trim(),
      pages: pages ? parseInt(pages) : null,
      language: language || 'kz',
      addedBy: req.userId
    };
    
    // Добавляем файлы если они загружены
    if (req.files) {
      if (req.files['coverImage']) {
        bookData.coverImage = req.files['coverImage'][0].filename;
      }
      if (req.files['bookFile']) {
        const bookFile = req.files['bookFile'][0];
        bookData.bookFile = bookFile.filename;
        bookData.fileType = bookFile.originalname.endsWith('.pdf') ? 'pdf' : 'epub';
      }
    }
    
    const book = new Book(bookData);
    await book.save();
    
    res.status(201).json({
      success: true,
      message: 'Кітап сәтті қосылды',
      book: {
        id: book._id,
        title: book.title,
        author: book.author
      }
    });
  } catch (err) {
    console.error('Кітап қосу қатесі:', err);
    res.status(500).json({ 
      success: false,
      error: 'Кітап қосу кезінде қате' 
    });
  }
});

// Error handling middleware
app.use((err, req, res, next) => {
  console.error('❌ Server error:', err.message);
  console.error('Stack:', err.stack);
  
  // Устанавливаем CORS заголовки даже для ошибок
  res.header('Access-Control-Allow-Origin', req.headers.origin || '*');
  res.header('Access-Control-Allow-Credentials', 'true');
  
  if (err.name === 'JsonWebTokenError') {
    return res.status(401).json({ 
      success: false,
      error: 'Токен жарамсыз' 
    });
  }
  
  if (err.name === 'TokenExpiredError') {
    return res.status(401).json({ 
      success: false,
      error: 'Токен мерзімі біткен' 
    });
  }
  
  if (err.name === 'ValidationError') {
    return res.status(400).json({ 
      success: false,
      error: 'Валидация қатесі',
      details: err.errors 
    });
  }
  
  if (err.code === 11000) {
    return res.status(400).json({ 
      success: false,
      error: 'Бұл email тіркелген' 
    });
  }
  
  res.status(500).json({ 
    success: false,
    error: 'Сервер қатесі',
    message: process.env.NODE_ENV === 'development' ? err.message : 'Қызмет уақытша қолжетімсіз'
  });
});

// 404 handler
app.use('*', (req, res) => {
  res.status(404).json({ 
    success: false,
    error: 'Маршрут табылмады',
    path: req.originalUrl,
    method: req.method
  });
});

// Запуск сервера
const PORT = process.env.PORT || 5000;
const server = app.listen(PORT, '0.0.0.0', () => {
  console.log(`\n🎉 =============================================`);
  console.log(`✅ KOqu сервері ${PORT} портында іске қосылды`);
  console.log(`🌐 Локальды адрес: http://localhost:${PORT}`);
  console.log(`🌐 Сетевой адрес: http://172.20.10.2:${PORT}`);
  console.log(`📁 Файлдар: http://localhost:${PORT}/uploads/`);
  console.log(`📚 API: http://localhost:${PORT}/api`);
  console.log(`🔧 CORS: Барлық локальды порттар рұқсат етілген`);
  console.log(`📊 MongoDB: ${mongoose.connection.readyState === 1 ? 'Қосылған' : 'Қосылмаған'}`);
  console.log(`📂 Uploads папкасында ${fs.readdirSync(uploadsDir).length} файл`);
  console.log(`🎯 Тест эндпоинттар:`);
  console.log(`   • Сервер статусы: http://localhost:${PORT}/api/health`);
  console.log(`   • Файлдар тізімі: http://localhost:${PORT}/api/check-files`);
  console.log(`   • PDF тест: http://localhost:${PORT}/uploads/gashyqtar.pdf`);
  console.log(`=============================================\n`);
});

// Graceful shutdown
process.on('SIGTERM', () => {
  console.log('SIGTERM сигнал алынды. Сервер жабылуда...');
  server.close(() => {
    console.log('Сервер жабылды');
    mongoose.connection.close(false, () => {
      console.log('MongoDB қосылымы жабылды');
      process.exit(0);
    });
  });
});

// Обработка необработанных исключений
process.on('uncaughtException', (err) => {
  console.error('UNCAUGHT EXCEPTION! 💥 Сервер жабылуда...');
  console.error(err.name, err.message);
  process.exit(1);
});

process.on('unhandledRejection', (err) => {
  console.error('UNHANDLED REJECTION! 💥 Сервер жабылуда...');
  console.error(err);
  server.close(() => {
    process.exit(1);
  });
});