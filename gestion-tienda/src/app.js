import express from "express";
import cors from "cors";
import { connectDB } from "./config/mongo.js";
import productoRoutes from "./routes/productoRoutes.js";
import pedidoRoutes from "./routes/pedidoRoutes.js";
import 'dotenv/config';

const app = express();
app.use(cors());
app.use(express.json());

// Responder favicon.ico para evitar 404s en la consola del navegador
app.get('/favicon.ico', (req, res) => {
	// Envío un SVG pequeño en línea como favicon para evitar depender de un archivo estático
	res.setHeader('Content-Type', 'image/svg+xml');
	res.send('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64"><rect width="100%" height="100%" fill="#0b5fff"/><text x="50%" y="50%" font-size="28" fill="white" dy=".35em" text-anchor="middle">GT</text></svg>');
});

app.use("/api/productos", productoRoutes);
app.use("/api/pedidos", pedidoRoutes);

await connectDB();

app.listen(process.env.PORT, () => console.log(`Servidor en puerto ${process.env.PORT}`));
