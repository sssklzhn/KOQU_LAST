const mongoose = require('mongoose');
require('dotenv').config();

// Подключаемся к MongoDB
mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/koqu_db');

// Схема книги (такая же как в server.js)
const bookSchema = new mongoose.Schema({
  title: { type: String, required: true },
  author: { type: String, required: true },
  description: { type: String },
  genre: { type: String, required: true },
  coverImage: { type: String },
  bookFile: { type: String, required: true },
  fileType: { type: String, default: 'pdf' },
  pages: { type: Number },
  language: { type: String, default: 'kz' },
  addedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User' },
  createdAt: { type: Date, default: Date.now }
});

// Модель книги
const Book = mongoose.model('Book', bookSchema);

// Модель пользователя для админа
const userSchema = new mongoose.Schema({
  name: { type: String, required: true },
  email: { type: String, required: true, unique: true },
  password: { type: String, required: true },
  role: { type: String, default: 'user' },
  readingProgress: [{
    bookId: String,
    lastPage: Number,
    lastRead: Date
  }],
  createdAt: { type: Date, default: Date.now }
});

const User = mongoose.model('User', userSchema);

// Данные книг (убедитесь что эти PDF файлы есть в папке uploads)
const sampleBooks = [
      {
        title: 'Абай жолы',
        author: 'Мухтар Ауэзов',
        description: 'Абай Құнанбаевтың өмірі мен шығармашылығы туралы роман-эпопея',
        genre: 'Әдебиет',
        bookFile: 'abaijoly.pdf',
        pages: 284,
        language: 'kz',
        coverImage: 'abai_cover.jpg'
      },
      {
        title: 'Абайдың поэтикалық әлемі',
        author: 'А.Б. Темірболат',
        description: 'Абайдың поэтикалық әлемі',
        genre: 'Әдебиет',
        bookFile: 'abay_poetry.pdf',
        pages: 190,
        language: 'kz',
        coverImage: 'karash_cover.jpg'
      },
      {
        title: 'Ғашықтар',
        author: 'Ілияс Есенберлин',
        description: 'Қазақ даласының табиғаты мен адамдардың өмірі туралы шығарма',
        genre: 'Әдебиет',
        bookFile: 'gashyqtar.pdf',
        pages: 280,
        language: 'kz',
        coverImage: 'botagoz_cover.jpg'
      },
      {
        title: 'Буратино',
        author: 'Алексей Толстой',
        description: 'Алтын кілт пен шытырман оқиғалар туралы ертегі',
        genre: 'Әдебиет',
        bookFile: 'buratino.pdf',
        pages: 66,
        language: 'rs',
        coverImage: 'buratino_cover.jpg'
      },
      {
        title: 'Кішкентай ханзада',
        author: 'Антуан Экзюпери',
        description: 'Балалар мен ересектерге арналған философиялық ертегі',
        genre: 'Әдебиет',
        bookFile: 'little_prince.pdf',
        pages: 42,
        language: 'rs',
        coverImage: 'little_prince_cover.jpg'
      },
      {
        title: 'Табиғат тарихының беттері',
        author: 'Болат Байшашов',
        description: 'Қазақ табиғаты мен экологиясы туралы ғылыми-популярлық кітап',
        genre: 'Тарих',
        bookFile: 'nature_history.pdf',
        pages: 97,
        language: 'kz',
        coverImage: 'nature_history_cover.jpg'
      },
      {
        title: 'Алтын Орда',
        author: 'Ілияс Есенберлин',
        description: 'Алтын Орда тарихы туралы тарихи роман',
        genre: 'Тарих',
        bookFile: 'AltynOrda.pdf',
        pages: 306,
        language: 'kz',
        coverImage: 'nature_history_cover.jpg'
      },
      {
        title: 'Думай медленно... решай быстро',
        author: 'Даниэль Канеман',
        description: 'Когнитивные искажения и принятие решений',
        genre: 'Психология',
        bookFile: 'thinking.pdf',
        pages: 621,
        language: 'rs',
        coverImage: 'nature_history_cover.jpg'
      },
    ];

async function addSampleBooks() {
  try {
    console.log('📚 Кітаптарды қосу басталды...');
    
    // Ищем админа или создаем демо админа
    let admin = await User.findOne({ email: 'admin@koqu.kz' });
    
    if (!admin) {
      console.log('👑 Администратор табылмады, демо админ құрылады...');
      admin = new User({
        name: 'Администратор',
        email: 'admin@koqu.kz',
        password: 'demo_admin_password',
        role: 'admin'
      });
      await admin.save();
      console.log('✅ Демо администратор құрылды');
    }
    
    const addedBooks = [];
    const skippedBooks = [];
    
    for (const bookData of sampleBooks) {
      // Проверяем существует ли уже такая книга
      const existingBook = await Book.findOne({ 
        title: bookData.title, 
        author: bookData.author 
      });
      
      if (existingBook) {
        console.log(`⏭️  "${bookData.title}" кітабы бар болып тұр, өткізіп жіберілді`);
        skippedBooks.push(bookData.title);
        continue;
      }
      
      // Создаем новую книгу
      const book = new Book({
        ...bookData,
        addedBy: admin._id,
        coverImage: `${bookData.bookFile.replace('.pdf', '_cover.jpg')}`
      });
      
      await book.save();
      addedBooks.push(book.title);
      console.log(`✅ "${bookData.title}" кітабы қосылды`);
      
      // Небольшая задержка между добавлениями
      await new Promise(resolve => setTimeout(resolve, 100));
    }
    
    console.log('\n🎉 Процесс аяқталды!');
    console.log(`✅ Қосылды: ${addedBooks.length} кітап`);
    console.log(`⏭️  Өткізілді: ${skippedBooks.length} кітап`);
    
    if (addedBooks.length > 0) {
      console.log('\n📖 Қосылған кітаптар:');
      addedBooks.forEach((title, index) => {
        console.log(`  ${index + 1}. ${title}`);
      });
    }
    
    if (skippedBooks.length > 0) {
      console.log('\n📚 Бар болып тұрған кітаптар:');
      skippedBooks.forEach((title, index) => {
        console.log(`  ${index + 1}. ${title}`);
      });
    }
    
    // Показываем общую статистику
    const totalBooks = await Book.countDocuments();
    console.log(`\n📊 Барлығы базада: ${totalBooks} кітап`);
    
  } catch (error) {
    console.error('❌ Қате орын алды:', error.message);
    console.error('Толық қате:', error);
  } finally {
    // Закрываем соединение с MongoDB
    await mongoose.disconnect();
    console.log('\n🔌 MongoDB қосылымы жабылды');
    process.exit(0);
  }
}

// Запускаем функцию
addSampleBooks();