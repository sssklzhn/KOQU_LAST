const mongoose = require('mongoose');
const Book = require('./models/Book'); // Предполагая, что у вас есть модель

mongoose.connect('mongodb://localhost:27017/koqu_db');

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


async function addBooks() {
  for (const bookData of sampleBooks) {
    const book = new Book(bookData);
    await book.save();
    console.log(`Кітап қосылды: ${bookData.title}`);
  }
  mongoose.disconnect();
}

addBooks();