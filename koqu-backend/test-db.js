const mongoose = require('mongoose');
require('dotenv').config();

mongoose.connect(process.env.MONGODB_URI || 'mongodb://localhost:27017/koqu_db');

const bookSchema = new mongoose.Schema({
  title: String,
  author: String,
  description: String,
  genre: String,
  coverImage: String,
  bookFile: String,
  fileType: String,
  pages: Number,
  language: String,
  addedBy: mongoose.Schema.Types.ObjectId,
  createdAt: Date
});

const Book = mongoose.model('Book', bookSchema);

async function testDatabase() {
  try {
    console.log('🔍 Базаны тексеру...');
    
    // Подсчет книг
    const count = await Book.countDocuments();
    console.log(`📚 Базада барлығы: ${count} кітап`);
    
    // Показать первые 5 книг
    const books = await Book.find().limit(5).sort({ createdAt: -1 });
    
    if (books.length > 0) {
      console.log('\n📖 Соңғы 5 кітап:');
      books.forEach((book, index) => {
        console.log(`\n${index + 1}. ${book.title}`);
        console.log(`   Автор: ${book.author}`);
        console.log(`   Жанр: ${book.genre}`);
        console.log(`   Файл: ${book.bookFile}`);
        console.log(`   Беттер: ${book.pages || 'белгісіз'}`);
        console.log(`   Қосылған: ${book.createdAt.toLocaleDateString()}`);
      });
    } else {
      console.log('❌ Базада кітаптар жоқ');
    }
    
  } catch (error) {
    console.error('❌ Қате:', error.message);
  } finally {
    await mongoose.disconnect();
    console.log('\n✅ Тест аяқталды');
  }
}

testDatabase();