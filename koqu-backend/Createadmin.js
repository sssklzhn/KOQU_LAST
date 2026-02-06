const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

mongoose.connect('mongodb://localhost:27017/koqu_db');

const userSchema = new mongoose.Schema({
  name: String,
  email: String,
  password: String,
  role: String
});

const User = mongoose.model('User', userSchema);

async function createAdmin() {
  const hashedPassword = await bcrypt.hash('admin123', 10);
  
  const admin = new User({
    name: 'Администратор',
    email: 'admin@koqu.kz',
    password: hashedPassword,
    role: 'admin'
  });

  await admin.save();
  console.log('Администратор сәтті құрылды!');
  mongoose.disconnect();
}

createAdmin();