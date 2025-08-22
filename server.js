const express = require('express');
const axios = require('axios');

const app = express();
const PORT = process.env.PORT || 3000;

app.get('/', async (req, res) => {
  try {
    const clientIp = req.headers['x-forwarded-for'] || 
                     req.headers['x-real-ip'] || 
                     req.connection.remoteAddress || 
                     req.socket.remoteAddress ||
                     (req.connection.socket ? req.connection.socket.remoteAddress : null);

    const ip = clientIp && clientIp !== '::1' && clientIp !== '127.0.0.1' ? 
               clientIp.split(',')[0].trim() : 
               await getPublicIp();

    const location = await getLocation(ip);

    res.json({
      ip: ip,
      location: location
    });
  } catch (error) {
    res.status(500).json({
      error: 'Failed to get IP or location information',
      ip: null,
      location: null
    });
  }
});

async function getPublicIp() {
  try {
    const response = await axios.get('https://api.ipify.org?format=json', { timeout: 5000 });
    return response.data.ip;
  } catch (error) {
    return 'unknown';
  }
}

async function getLocation(ip) {
  try {
    const response = await axios.get(`http://ip-api.com/json/${ip}`, { timeout: 5000 });
    const data = response.data;
    
    if (data.status === 'success') {
      return {
        country: data.country,
        countryCode: data.countryCode,
        region: data.regionName,
        city: data.city,
        timezone: data.timezone,
        isp: data.isp
      };
    } else {
      return 'unknown';
    }
  } catch (error) {
    return 'unknown';
  }
}

app.listen(PORT, () => {
  console.log(`Server running on port ${PORT}`);
});