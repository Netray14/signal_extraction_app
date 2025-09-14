import React from "react";
import { BrowserRouter as Router, Routes, Route, Link, useNavigate } from "react-router-dom";
import { motion } from "framer-motion";
// shadcn/ui components (assumed available in your environment)
import { Button } from "@/components/ui/button";
import { Card, CardContent, CardHeader, CardTitle, CardDescription } from "@/components/ui/card";
import { Input } from "@/components/ui/input";
import { Switch } from "@/components/ui/switch";
import { Label } from "@/components/ui/label";
import { Avatar, AvatarImage, AvatarFallback } from "@/components/ui/avatar";
import { Table, TableBody, TableCaption, TableCell, TableHead, TableHeader, TableRow } from "@/components/ui/table";
import { ArrowUpRight, ArrowDownLeft, Search, Settings } from "lucide-react";

// charts
import { LineChart, Line, XAxis, YAxis, Tooltip, ResponsiveContainer, ComposedChart, Bar } from "recharts";

// Tailwind-based layout + mock data
const mockStockData = Array.from({ length: 40 }).map((_, i) => {
  const base = 150 + Math.sin(i / 5) * 4 + Math.random() * 2;
  return {
    timestamp: new Date(Date.now() - (40 - i) * 5 * 60 * 1000).toISOString(),
    close: Number((base + (Math.random() - 0.5) * 2).toFixed(2)),
  };
});

const mockSignals = mockStockData.map((d, i) => ({
  ...d,
  signal: i % 10 === 2 ? "BUY" : i % 7 === 0 ? "SELL" : "HOLD",
}));

const mockNews = [
  { publishedAt: new Date().toISOString(), title: "Company A posts strong earnings", polarity: 0.34, source: "Bloomberg" },
  { publishedAt: new Date(Date.now() - 1000 * 60 * 60).toISOString(), title: "Regulatory headwinds for Sector X", polarity: -0.45, source: "Reuters" },
  { publishedAt: new Date(Date.now() - 1000 * 60 * 120).toISOString(), title: "New partnership announced between A & B", polarity: 0.18, source: "CNBC" },
];

function TopNav({ onToggleDark }) {
  return (
    <div className="flex items-center justify-between px-4 py-3 bg-white/60 backdrop-blur-sm border-b">
      <div className="flex items-center gap-3">
        <div className="text-2xl font-bold text-slate-800">SignalX</div>
        <div className="text-sm text-slate-500">Market + News Signals</div>
      </div>
      <div className="flex items-center gap-3">
        <div className="hidden md:flex items-center gap-3">
          <div className="flex items-center gap-2 p-2 rounded bg-slate-50">
            <Search className="w-4 h-4 text-slate-400" />
            <input placeholder="Search ticker or company" className="bg-transparent outline-none text-sm" />
          </div>
        </div>
        <div className="flex items-center gap-4">
          <Button size="sm">Connect</Button>
          <div className="flex items-center gap-2">
            <Label className="text-sm">Dark</Label>
            <Switch id="theme" onClick={onToggleDark} />
          </div>
        </div>
      </div>
    </div>
  );
}

function Sidebar() {
  return (
    <aside className="w-64 border-r bg-white/50 p-4 hidden md:flex flex-col gap-4">
      <div className="flex items-center gap-3">
        <Avatar>
          <AvatarImage src="https://avatars.dicebear.com/api/initials/SX.svg" />
          <AvatarFallback>SX</AvatarFallback>
        </Avatar>
        <div>
          <div className="font-semibold">Alex Trader</div>
          <div className="text-xs text-slate-500">@alex</div>
        </div>
      </div>

      <nav className="flex flex-col gap-2 mt-4">
        <Link to="/" className="px-3 py-2 rounded hover:bg-slate-100">Dashboard</Link>
        <Link to="/signals" className="px-3 py-2 rounded hover:bg-slate-100">Signal Explorer</Link>
        <Link to="/backtest" className="px-3 py-2 rounded hover:bg-slate-100">Backtesting</Link>
        <Link to="/explain" className="px-3 py-2 rounded hover:bg-slate-100">Explainability</Link>
        <Link to="/settings" className="px-3 py-2 rounded hover:bg-slate-100">Settings</Link>
      </nav>

      <div className="mt-auto">
        <Card>
          <CardHeader>
            <CardTitle>Live Market</CardTitle>
            <CardDescription className="text-xs">AAPL • $150.24</CardDescription>
          </CardHeader>
          <CardContent>
            <div className="text-sm text-slate-600">Next update in 00:03</div>
          </CardContent>
        </Card>
      </div>
    </aside>
  );
}

function KPIBar() {
  return (
    <div className="grid grid-cols-1 sm:grid-cols-3 gap-4">
      <Card>
        <CardContent>
          <div className="text-xs text-slate-500">Portfolio Return</div>
          <div className="text-2xl font-bold">+8.4%</div>
        </CardContent>
      </Card>
      <Card>
        <CardContent>
          <div className="text-xs text-slate-500">Signal Accuracy</div>
          <div className="text-2xl font-bold">72%</div>
        </CardContent>
      </Card>
      <Card>
        <CardContent>
          <div className="text-xs text-slate-500">Market Sentiment</div>
          <div className="text-2xl font-bold">Positive</div>
        </CardContent>
      </Card>
    </div>
  );
}

function DashboardPage() {
  return (
    <motion.div initial={{ opacity: 0 }} animate={{ opacity: 1 }} className="p-6">
      <KPIBar />

      <div className="mt-6 grid grid-cols-1 lg:grid-cols-3 gap-6">
        <div className="lg:col-span-2">
          <Card>
            <CardHeader>
              <CardTitle>Price & Signals</CardTitle>
              <CardDescription>Interactive price chart with BUY/SELL markers</CardDescription>
            </CardHeader>
            <CardContent>
              <div style={{ height: 360 }}>
                <ResponsiveContainer width="100%" height={320}>
                  <ComposedChart data={mockSignals}>
                    <XAxis dataKey="timestamp" hide />
                    <YAxis domain={["dataMin - 5", "dataMax + 5"]} />
                    <Tooltip />
                    <Line type="monotone" dataKey="close" stroke="#0ea5e9" dot={false} />
                    {/* Add markers by rendering small bars for BUY/SELL */}
                    <Bar dataKey={(d) => (d.signal === 'BUY' ? d.close : null)} fill="rgba(34,197,94,0.5)" />
                  </ComposedChart>
                </ResponsiveContainer>
              </div>
            </CardContent>
          </Card>

          <div className="mt-6">
            <Card>
              <CardHeader>
                <CardTitle>Recent News & Sentiment</CardTitle>
                <CardDescription>Stream of news linked to signals</CardDescription>
              </CardHeader>
              <CardContent>
                <div className="space-y-3">
                  {mockNews.map((n, idx) => (
                    <div key={idx} className="p-3 rounded border hover:shadow-sm flex justify-between">
                      <div>
                        <div className="font-medium">{n.title}</div>
                        <div className="text-xs text-slate-500">{n.source} • {new Date(n.publishedAt).toLocaleString()}</div>
                      </div>
                      <div className="flex items-center gap-2">
                        <div className={`px-2 py-1 rounded text-sm ${n.polarity > 0 ? 'bg-emerald-100 text-emerald-700' : n.polarity < 0 ? 'bg-rose-100 text-rose-700' : 'bg-slate-100 text-slate-700'}`}>
                          {n.polarity > 0 ? 'Positive' : n.polarity < 0 ? 'Negative' : 'Neutral'}
                        </div>
                        <Button size="sm">Open</Button>
                      </div>
                    </div>
                  ))}
                </div>
              </CardContent>
            </Card>
          </div>
        </div>

        <div>
          <Card>
            <CardHeader>
              <CardTitle>Signal Quick View</CardTitle>
              <CardDescription>Latest signals & confidence</CardDescription>
            </CardHeader>
            <CardContent>
              <Table>
                <TableHeader>
                  <TableRow>
                    <TableHead>Time</TableHead>
                    <TableHead>Price</TableHead>
                    <TableHead>Signal</TableHead>
                  </TableRow>
                </TableHeader>
                <TableBody>
                  {mockSignals.slice(-6).reverse().map((r, idx) => (
                    <TableRow key={idx}>
                      <TableCell>{new Date(r.timestamp).toLocaleTimeString()}</TableCell>
                      <TableCell>${r.close}</TableCell>
                      <TableCell>
                        <div className={`inline-flex items-center gap-2 px-2 py-1 rounded text-sm ${r.signal === 'BUY' ? 'bg-emerald-100 text-emerald-700' : r.signal === 'SELL' ? 'bg-rose-100 text-rose-700' : 'bg-slate-100 text-slate-700'}`}>
                          {r.signal}
                        </div>
                      </TableCell>
                    </TableRow>
                  ))}
                </TableBody>
              </Table>
            </CardContent>
          </Card>

          <div className="mt-4">
            <Card>
              <CardHeader>
                <CardTitle>Quick Actions</CardTitle>
              </CardHeader>
              <CardContent>
                <div className="flex flex-col gap-2">
                  <Button>Run Backtest</Button>
                  <Button variant="outline">Export Signals</Button>
                </div>
              </CardContent>
            </Card>
          </div>
        </div>
      </div>
    </motion.div>
  );
}

function SignalsPage() {
  return (
    <div className="p-6">
      <Card>
        <CardHeader>
          <CardTitle>Signal Explorer</CardTitle>
          <CardDescription>Filter and inspect generated signals</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="flex gap-4 mb-4">
            <Input placeholder="Filter by ticker or sentiment" />
            <Button>Apply</Button>
          </div>
          <Table>
            <TableHeader>
              <TableRow>
                <TableHead>Time</TableHead>
                <TableHead>Price</TableHead>
                <TableHead>Signal</TableHead>
                <TableHead>News</TableHead>
              </TableRow>
            </TableHeader>
            <TableBody>
              {mockSignals.slice().reverse().map((r, idx) => (
                <TableRow key={idx}>
                  <TableCell>{new Date(r.timestamp).toLocaleTimeString()}</TableCell>
                  <TableCell>${r.close}</TableCell>
                  <TableCell>
                    <div className={`inline-flex items-center gap-2 px-2 py-1 rounded text-sm ${r.signal === 'BUY' ? 'bg-emerald-100 text-emerald-700' : r.signal === 'SELL' ? 'bg-rose-100 text-rose-700' : 'bg-slate-100 text-slate-700'}`}>
                      {r.signal}
                    </div>
                  </TableCell>
                  <TableCell>
                    <div className="text-sm text-slate-600">{mockNews[0].title}</div>
                  </TableCell>
                </TableRow>
              ))}
            </TableBody>
          </Table>
        </CardContent>
      </Card>
    </div>
  );
}

function BacktestPage() {
  const series = mockStockData.map((d) => ({ timestamp: d.timestamp, close: d.close }));
  const equity = series.map((s, i) => ({ ...s, equity: 10000 + i * (s.close - 149) }));
  return (
    <div className="p-6">
      <Card>
        <CardHeader>
          <CardTitle>Backtesting</CardTitle>
          <CardDescription>Strategy performance vs benchmark</CardDescription>
        </CardHeader>
        <CardContent>
          <div style={{ height: 360 }}>
            <ResponsiveContainer width="100%" height={320}>
              <LineChart data={equity}>
                <XAxis dataKey="timestamp" hide />
                <YAxis />
                <Tooltip />
                <Line type="monotone" dataKey="equity" stroke="#06b6d4" dot={false} />
              </LineChart>
            </ResponsiveContainer>
          </div>

          <div className="grid grid-cols-1 sm:grid-cols-3 gap-4 mt-4">
            <Card>
              <CardContent>
                <div className="text-xs text-slate-500">Sharpe Ratio</div>
                <div className="text-2xl font-bold">1.12</div>
              </CardContent>
            </Card>
            <Card>
              <CardContent>
                <div className="text-xs text-slate-500">Max Drawdown</div>
                <div className="text-2xl font-bold">-6.4%</div>
              </CardContent>
            </Card>
            <Card>
              <CardContent>
                <div className="text-xs text-slate-500">Total Return</div>
                <div className="text-2xl font-bold">+8.2%</div>
              </CardContent>
            </Card>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}

function ExplainPage() {
  const sample = mockSignals[mockSignals.length - 5];
  return (
    <div className="p-6">
      <Card>
        <CardHeader>
          <CardTitle>Explainability</CardTitle>
          <CardDescription>Why was this signal generated?</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="flex gap-6">
            <div className="w-2/3">
              <div className="mb-4">
                <div className="text-sm text-slate-500">Signal</div>
                <div className="text-xl font-bold">{sample.signal} • {new Date(sample.timestamp).toLocaleString()}</div>
              </div>

              <div className="mb-4">
                <div className="text-sm text-slate-500">Reason</div>
                <div className="p-4 bg-slate-50 rounded">Price above SMA + positive news sentiment (headline: "{mockNews[0].title}")</div>
              </div>

              <div>
                <div className="text-sm text-slate-500">Linked News</div>
                <div className="p-4 border rounded mt-2">
                  <div className="font-medium">{mockNews[0].title}</div>
                  <div className="text-xs text-slate-500">{mockNews[0].source} • {new Date(mockNews[0].publishedAt).toLocaleString()}</div>
                  <div className="mt-2 text-sm">Sentiment: Positive • Polarity: {mockNews[0].polarity}</div>
                </div>
              </div>
            </div>

            <div className="w-1/3">
              <Card>
                <CardHeader>
                  <CardTitle>Signal Breakdown</CardTitle>
                </CardHeader>
                <CardContent>
                  <div className="text-sm">Close: ${sample.close}</div>
                  <div className="text-sm">SMA(5): ${(sample.close - 1).toFixed(2)}</div>
                  <div className="text-sm">News Polarity: +0.34</div>
                </CardContent>
              </Card>
            </div>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}

function SettingsPage() {
  return (
    <div className="p-6">
      <Card>
        <CardHeader>
          <CardTitle>Settings</CardTitle>
          <CardDescription>Configure API keys, notifications and preferences</CardDescription>
        </CardHeader>
        <CardContent>
          <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
            <div>
              <Label>Alpha Vantage Key</Label>
              <Input placeholder="Enter Alpha Vantage API key" />
            </div>
            <div>
              <Label>NewsAPI Key</Label>
              <Input placeholder="Enter NewsAPI key" />
            </div>
          </div>

          <div className="mt-4">
            <Button>Save Settings</Button>
          </div>
        </CardContent>
      </Card>
    </div>
  );
}

export default function SignalExtractionApp() {
  const [dark, setDark] = React.useState(false);
  React.useEffect(() => {
    if (dark) document.documentElement.classList.add("dark");
    else document.documentElement.classList.remove("dark");
  }, [dark]);

  return (
    <Router>
      <div className="min-h-screen bg-slate-50 dark:bg-slate-900 text-slate-900 dark:text-slate-100">
        <TopNav onToggleDark={() => setDark((s) => !s)} />
        <div className="flex">
          <Sidebar />
          <main className="flex-1">
            <Routes>
              <Route path="/" element={<DashboardPage />} />
              <Route path="/signals" element={<SignalsPage />} />
              <Route path="/backtest" element={<BacktestPage />} />
              <Route path="/explain" element={<ExplainPage />} />
              <Route path="/settings" element={<SettingsPage />} />
            </Routes>
          </main>
        </div>
      </div>
    </Router>
  );
}
