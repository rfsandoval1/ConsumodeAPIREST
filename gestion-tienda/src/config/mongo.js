import mongoose from "mongoose";
import 'dotenv/config';

// Logueo de eventos de conexión para diagnóstico
mongoose.connection.on('connected', () => console.log('Mongoose: conexión establecida'));
mongoose.connection.on('error', (err) => console.error('Mongoose: error de conexión', err && err.message ? err.message : err));
mongoose.connection.on('disconnected', () => console.warn('Mongoose: desconectado'));

export async function connectDB() {
  try {
    console.log('Conectando a MongoDB en', process.env.MONGO_URI);
    // Use a short server selection timeout so connection failures surface quickly
    await mongoose.connect(process.env.MONGO_URI, { serverSelectionTimeoutMS: 5000 });
    console.log("Conectado a MongoDB");
  } catch (e) {
    console.error("Error de conexión a MongoDB:", e && e.message ? e.message : e);
    // Falla rápido para que nodemon muestre el error y no siga intentando operaciones que bloqueen
    process.exit(1);
  }
}
