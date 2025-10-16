const express = require('express');
const { exec } = require('child_process');
const app = express();
const port = 3000;

app.use(express.json());
app.use(express.static('.')); // Serve HTML file

app.get('/check-system', (req, res) => {
  // Run PowerShell script to get system data
  exec('powershell -ExecutionPolicy Bypass -File SystemInfo.ps1', (error, stdout, stderr) => {
    if (error) {
      res.json({ error: 'Failed to run PowerShell script' });
      return;
    }
    res.json(parseOutput(stdout));
  });
});

// Parse PowerShell output to JSON
function parseOutput(output) {
  const lines = output.split('\n');
  const data = {};
  lines.forEach(line => {
    const [key, value] = line.split(': ');
    if (key && value) data[key.trim()] = value.trim();
  });
  return data;
}

app.listen(port, () => {
  console.log(`Server running on http://localhost:${port}`);
});