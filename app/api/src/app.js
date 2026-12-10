import express from 'express';
import healthRouter from './routes/health.js';

const app = express();

app.disable('x-powered-by');
app.use(express.json());

// Every route live under /api/v1 -> we can create /api/v2 later without breaking the mobile app
app.use('/api/v1/health', healthRouter);

// 404 for unknow API routes (JSON, not HTML)
app.use('/api', (req , res) => {
    res.status(404).json({ error: 'Not found' });
});

// Error handler: Express recognises it by its 4 parameters
app.use((err, req, res, next) => {
    console.error(err);
    res.status(500).json({ error: 'Internal server error' });
});

export default app;