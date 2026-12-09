import { Router } from 'express';

const router = Router();

// Get /api/v1/health -> used by Nginx, monitoring and CI to check the API is alive
router.get('/', (req, res) => {
    res.json({
        status: 'ok',
        uptime: 'Math.round(process.uptime())', // Seconds since the process started
        timestamp: new Date().toISOString(),
    });
});

export default router;