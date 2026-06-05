import { existsSync, mkdirSync, rmSync, writeFileSync } from 'node:fs';
import { join, resolve } from 'node:path';
import { spawnSync } from 'node:child_process';

const root = resolve(process.cwd());
const imageDir = join(root, 'images');
const sourceDir = join(imageDir, 'source');
mkdirSync(sourceDir, { recursive: true });

const flows = [
  {
    file: 'flow-app-startup',
    title: 'App Startup',
    subtitle: 'Initialize configuration, services, cache, and main shell.',
    steps: ['Open app', 'Load environment', 'Initialize Supabase', 'Open local cache', 'Show main shell'],
  },
  {
    file: 'flow-language-selection',
    title: 'Language Selection',
    subtitle: 'Switch locale and refresh content surfaces.',
    steps: ['Tap language', 'Choose Arabic or English', 'Update app locale', 'Refresh view models', 'Render localized copy'],
  },
  {
    file: 'flow-region-selection',
    title: 'Region Selection',
    subtitle: 'Select a Sharqia region and open city information.',
    steps: ['Tap region', 'Show region sheet', 'Select city', 'Update selected region', 'Open city info'],
  },
  {
    file: 'flow-search-destination',
    title: 'Destination Search',
    subtitle: 'Find a destination by title, subtitle, or summary.',
    steps: ['Open search', 'Enter query', 'Filter destinations', 'Show results or empty state', 'Open detail page'],
  },
  {
    file: 'flow-destination-detail',
    title: 'Destination Details',
    subtitle: 'Move from discovery to decision and booking.',
    steps: ['Tap card', 'Show hero and rating', 'Read details', 'Use actions', 'Start booking'],
  },
  {
    file: 'flow-favorites',
    title: 'Favorites',
    subtitle: 'Save and revisit destinations.',
    steps: ['Tap heart', 'Store destination ID', 'Open Favorites', 'Resolve cached destination', 'Open or remove item'],
  },
  {
    file: 'flow-auth',
    title: 'Authentication',
    subtitle: 'Sign in, create account, reset password, or continue as guest.',
    steps: ['Open auth', 'Choose mode', 'Enter credentials', 'Validate fields', 'Submit to Supabase', 'Show success or error'],
  },
  {
    file: 'flow-free-ticket',
    title: 'Free Ticket Booking',
    subtitle: 'Create a free ticket after authentication.',
    steps: ['Tap Book Now', 'Require sign-in', 'Call ticket RPC', 'Save display context', 'Refresh wallet', 'Open Tickets'],
  },
  {
    file: 'flow-paid-ticket',
    title: 'Paid Ticket Purchase',
    subtitle: 'Complete Moyasar payment and server-side verification.',
    steps: ['Tap Book Now', 'Open checkout', 'Pay by card or Apple Pay', 'Complete 3D Secure', 'Verify payment server-side', 'Create ticket', 'Refresh wallet'],
  },
  {
    file: 'flow-ticket-qr',
    title: 'Ticket QR Display',
    subtitle: 'Present and refresh a visitor ticket QR code.',
    steps: ['Open Tickets', 'Select ticket', 'Show QR sheet', 'Present QR', 'Refresh token if needed'],
  },
  {
    file: 'flow-ticket-scan',
    title: 'Visitor Ticket Scanning',
    subtitle: 'Scanner staff validates a visitor QR code.',
    steps: ['Scanner signs in', 'Open scanner shell', 'Start camera', 'Read QR token', 'Validate via RPC', 'Show accepted or rejected', 'Block duplicate scan'],
  },
  {
    file: 'flow-ai-concierge',
    title: 'AI Concierge',
    subtitle: 'Ask travel questions with backend or local fallback responses.',
    steps: ['Open AI concierge', 'Read suggestions', 'Send message', 'Call backend RPC', 'Use fallback if needed', 'Display response'],
  },
  {
    file: 'flow-essentials',
    title: 'Travel Essentials',
    subtitle: 'Open contacts, bookings, guides, and external resources.',
    steps: ['Open Essentials', 'Choose category', 'Call number or open link', 'Show detail page', 'Handle launch errors'],
  },
  {
    file: 'flow-content-approval',
    title: 'Future Content Approval',
    subtitle: 'Govern publication of content, campaigns, and provider records.',
    steps: ['Submit content', 'Initial review', 'Client approval', 'Onboard or revise', 'Activate item', 'Publish to users'],
  },
  {
    file: 'flow-visit-card',
    title: 'Future Visit Card',
    subtitle: 'Claim and redeem local discounts.',
    steps: ['Open Visit Card', 'Browse discounts', 'Activate card', 'Show card code', 'Provider validates', 'Record redemption'],
  },
];

const screens = [
  ['screen-splash', 'Splash Screen', 'Brand entry screen before the main shell.', 'splash', ['Visit Sharqia wordmark', 'Short timed display', 'Optional current entry point']],
  ['screen-main-shell', 'Main Shell', 'Top app bar, page content, and bottom navigation.', 'shell', ['Brand and region selector', 'Search, language, AI, account actions', 'Home, Favorites, Tickets, Essentials tabs']],
  ['screen-home', 'Home Page', 'Main discovery feed for Sharqia content.', 'home', ['Featured carousel', 'Quick access and events', 'Offers, attractions, store, social links']],
  ['screen-region-picker', 'Region Picker', 'Bottom sheet for Eastern Province region selection.', 'sheetList', ['Dammam, Khobar, Al-Ahsa, and more', 'Selected region marker', 'City information action']],
  ['screen-city-about', 'City Information Page', 'Overview and practical city information.', 'article', ['City overview', 'Important places', 'Weather, season, tips']],
  ['screen-language-picker', 'Language Picker', 'Choose Arabic or English.', 'language', ['Arabic option', 'English option', 'Refresh localized content']],
  ['screen-search', 'Search Page', 'Full-screen destination search.', 'search', ['Search text field', 'Destination result rows', 'No results state']],
  ['screen-destination-detail', 'Destination Detail Page', 'Destination decision and booking surface.', 'detail', ['Hero image and rating', 'Actions and info cards', 'Sticky booking bar']],
  ['screen-getting-there', 'Getting There Sheet', 'Transport and map choices.', 'transport', ['Uber', 'Careem', 'Google Maps']],
  ['screen-auth', 'Authentication Page', 'Sign in, sign up, reset password, and guest browsing.', 'auth', ['Sign In and Create Account tabs', 'Email and password fields', 'Continue as guest when allowed']],
  ['screen-account', 'Account Page', 'Profile, tickets, settings, sign out, and delete account.', 'account', ['Profile identity', 'My Tickets shortcut', 'Settings rows and account actions']],
  ['screen-favorites', 'Favorites Page', 'Saved destinations list.', 'favorites', ['Favorite destination cards', 'Open detail', 'Remove favorite']],
  ['screen-payment', 'Payment Page', 'Moyasar checkout surface.', 'payment', ['Amount and currency', 'Apple Pay availability', 'Card form and 3D Secure']],
  ['screen-ticket-wallet', 'Tickets Page', 'Ticket wallet with QR actions.', 'wallet', ['Ticket cards', 'Status and validity', 'Show QR action']],
  ['screen-ticket-qr', 'Ticket QR Sheet', 'QR pass display for entry.', 'qr', ['Ticket title and status', 'Large QR code', 'Refresh QR action']],
  ['screen-scanner-role', 'Scanner Staff Interface', 'Dedicated shell for scanner-role users.', 'scannerRole', ['Scanner-only experience', 'Scan ticket action', 'Sign out']],
  ['screen-ticket-scanner', 'Ticket Scanner Page', 'Camera-based QR validation.', 'scanner', ['Camera preview', 'Scan frame overlay', 'Accepted or not accepted result']],
  ['screen-ai-concierge', 'AI Concierge Page', 'Travel assistant chat surface.', 'chat', ['Welcome message', 'Quick suggestions', 'Message input and response bubbles']],
  ['screen-essentials', 'Travel Essentials Page', 'Contacts, tools, and travel information.', 'essentials', ['Emergency and tourism contacts', 'My Booking', 'Useful apps, guides, weather']],
  ['screen-essentials-detail', 'Essentials Detail Page', 'External resources grouped by topic.', 'links', ['Intro text', 'Resource link rows', 'External launch feedback']],
  ['screen-placeholder', 'Placeholder Page', 'Fallback for unsupported navigation routes.', 'placeholder', ['Unsupported route icon', 'Title and subtitle', 'Should not appear in production']],
].map(([file, title, subtitle, template, callouts]) => ({ file, title, subtitle, template, callouts }));

const filenames = [...flows.map((f) => f.file), ...screens.map((s) => s.file)];

function tex(value) {
  return String(value)
    .replace(/\\/g, '\\textbackslash{}')
    .replace(/&/g, '\\&')
    .replace(/%/g, '\\%')
    .replace(/\$/g, '\\$')
    .replace(/#/g, '\\#')
    .replace(/_/g, '\\_')
    .replace(/\{/g, '\\{')
    .replace(/\}/g, '\\}')
    .replace(/~/g, '\\textasciitilde{}')
    .replace(/\^/g, '\\textasciicircum{}');
}

function pageHeader(number, title, subtitle) {
  return `
\\fill[bg] (current page.south west) rectangle (current page.north east);
\\node[anchor=north west,text=textPrimary,font=\\bfseries\\fontsize{28}{34}\\selectfont] at ([xshift=.65in,yshift=-.45in]current page.north west) {Figure ${number}. ${tex(title)}};
\\node[anchor=north west,text=muted,font=\\fontsize{12}{15}\\selectfont] at ([xshift=.65in,yshift=-.88in]current page.north west) {${tex(subtitle)}};
\\node[anchor=south east,text=muted,font=\\scriptsize] at ([xshift=-.55in,yshift=.32in]current page.south east) {Generated with LaTeX/TikZ for Visit Sharqia SRS};
`;
}

function flowPage(figure, number) {
  const steps = figure.steps;
  const chunks = [];
  for (let i = 0; i < steps.length; i += 5) chunks.push(steps.slice(i, i + 5));
  const nodeLines = [];
  let idx = 1;
  chunks.forEach((chunk, row) => {
    const y = chunks.length === 1 ? 0.15 : row === 0 ? 1.25 : -1.75;
    const count = chunk.length;
    chunk.forEach((step, col) => {
      const x = (col - (count - 1) / 2) * 3.1;
      nodeLines.push(`\\node[flowNode] (n${idx}) at (${x.toFixed(2)},${y.toFixed(2)}) {\\textbf{${idx}}\\\\ ${tex(step)}};`);
      idx += 1;
    });
  });
  const arrowLines = [];
  for (let i = 1; i < steps.length; i += 1) {
    arrowLines.push(`\\draw[flowArrow] (n${i}) -- (n${i + 1});`);
  }
  return `
\\begin{tikzpicture}[remember picture,overlay]
${pageHeader(number, figure.title, figure.subtitle)}
\\begin{scope}[shift={(current page.center)}]
${nodeLines.join('\n')}
${arrowLines.join('\n')}
\\node[anchor=north,text=muted,font=\\small,align=center,text width=12cm] at (0,-3.65) {This schematic represents the intended requirement flow. It is not a runtime screenshot.};
\\end{scope}
\\end{tikzpicture}
\\clearpage
`;
}

function rect(x1, y1, x2, y2, color = 'surface', border = 'border', radius = '4pt') {
  return `\\draw[rounded corners=${radius},fill=${color},draw=${border},line width=.7pt] (${x1},${y1}) rectangle (${x2},${y2});`;
}

function label(x, y, text, size = '\\scriptsize', color = 'textPrimary', width = '2.9cm') {
  return `\\node[anchor=west,text=${color},font=${size},align=left,text width=${width}] at (${x},${y}) {${tex(text)}};`;
}

function phoneBase(content) {
  return `
\\draw[rounded corners=18pt,fill=black,draw=border,line width=1pt] (-2.2,-3.82) rectangle (2.2,3.82);
\\draw[rounded corners=13pt,fill=bg,draw=none] (-1.94,-3.52) rectangle (1.94,3.52);
\\draw[rounded corners=2pt,fill=border,draw=none] (-.42,3.62) rectangle (.42,3.55);
${content}
`;
}

function topBar(title = 'Visit') {
  return `
${rect(-1.75, 2.82, 1.75, 3.32, 'surface', 'surface', '8pt')}
\\fill[fuchsia] (-1.55,3.08) circle (.12);
${label(-1.32,3.0,title,'\\tiny\\bfseries','textPrimary','2.3cm')}
`;
}

function bottomNav(active = 0) {
  const items = ['H', 'F', 'T', 'E'];
  const nodes = items.map((item, i) => {
    const x = -1.23 + i * .82;
    const color = i === active ? 'fuchsia' : 'border';
    return `\\fill[${color}] (${x},-3.12) circle (.16);\\node[text=textPrimary,font=\\tiny] at (${x},-3.12) {${item}};`;
  }).join('\n');
  return `
${rect(-1.75,-3.34,1.75,-2.82,'surface','surface','8pt')}
${nodes}
`;
}

function rows(labels, yStart = 1.9, count = labels.length) {
  return labels.slice(0, count).map((item, i) => {
    const y = yStart - i * .62;
    return `${rect(-1.55,${(y - .25).toFixed(2)},1.55,${(y + .22).toFixed(2)},'elevated','border','5pt')}
${label(-1.35,y - .05,item,'\\tiny','textPrimary','2.5cm')}`;
  }).join('\n');
}

function cards(labels, yStart = 1.75) {
  return labels.map((item, i) => {
    const y = yStart - i * .92;
    return `${rect(-1.55,${(y - .35).toFixed(2)},1.55,${(y + .32).toFixed(2)},'surface','border','7pt')}
\\draw[rounded corners=4pt,fill=blue,draw=none] (-1.42,${(y - .24).toFixed(2)}) rectangle (-.72,${(y + .21).toFixed(2)});
${label(-.58,y - .03,item,'\\tiny\\bfseries','textPrimary','1.85cm')}`;
  }).join('\n');
}

function screenContent(template) {
  switch (template) {
    case 'splash':
      return phoneBase(`
\\fill[fuchsia!35!bg] (-1.94,-3.52) rectangle (1.94,3.52);
\\fill[fuchsia] (0,.4) circle (.72);
\\node[text=textPrimary,font=\\bfseries\\large,align=center] at (0,-.55) {Visit\\\\Sharqia};
\\node[text=muted,font=\\tiny] at (0,-1.25) {Tourism companion};
`);
    case 'shell':
      return phoneBase(`${topBar('Sharqia')}${rect(-1.55,-2.35,1.55,2.45,'elevated','border','8pt')}${label(-1.32,2.1,'Main content area','\\tiny\\bfseries')}${cards(['Featured card','Quick access','Section list'],1.35)}${bottomNav(0)}`);
    case 'home':
      return phoneBase(`${topBar('Khobar')}${rect(-1.55,1.3,1.55,2.55,'blue','blue','8pt')}${label(-1.35,2.18,'Featured event','\\tiny\\bfseries')}${rows(['Quick access', 'Related events', 'Offers', 'Attractions', 'Visit Store'],.85,5)}${bottomNav(0)}`);
    case 'sheetList':
      return phoneBase(`${topBar('Region')}${rect(-1.7,-3.3,1.7,1.25,'surface','border','12pt')}${label(-1.35,.85,'Select Region','\\tiny\\bfseries')}${rows(['Khobar selected','Dammam','Al-Ahsa','Jubail','Qatif'],.35,5)}${bottomNav(0)}`);
    case 'article':
      return phoneBase(`${topBar('About city')}${rect(-1.55,1.75,1.55,2.55,'blue','blue','8pt')}${rows(['Overview','Important places','Weather','Best season','Practical tips'],1.25,5)}${bottomNav(0)}`);
    case 'language':
      return phoneBase(`${topBar('Language')}${rect(-1.7,-2.25,1.7,.85,'surface','border','12pt')}${label(-1.3,.45,'Language','\\tiny\\bfseries')}${rows(['English','Arabic'],-.15,2)}${bottomNav(0)}`);
    case 'search':
      return phoneBase(`${rect(-1.7,2.75,1.7,3.25,'surface','border','7pt')}${label(-1.45,2.93,'Search destinations...','\\tiny','muted')}${cards(['Khobar Corniche','Tarout Castle','Ithra'],1.9)}${bottomNav(0)}`);
    case 'detail':
      return phoneBase(`${rect(-1.94,1.22,1.94,3.52,'blue','blue','0pt')}${label(-1.48,1.55,'Destination title','\\tiny\\bfseries')}${rows(['Getting There   Website','Description','Info cards','AI concierge hint'],.85,4)}${rect(-1.75,-3.34,1.75,-2.68,'fuchsia','fuchsia','8pt')}${label(-1.22,-3.08,'Book now','\\tiny\\bfseries')}`);
    case 'transport':
      return phoneBase(`${topBar('Details')}${rect(-1.7,-3.1,1.7,.95,'surface','border','12pt')}${label(-1.35,.55,'Getting there','\\tiny\\bfseries')}${rows(['Uber','Careem','Google Maps'],0,3)}${bottomNav(0)}`);
    case 'auth':
      return phoneBase(`${rect(-1.05,2.35,1.05,2.75,'fuchsia','fuchsia','10pt')}${label(-.82,2.48,'Sign In | Create','\\tiny\\bfseries')}${rows(['Full name','Email address','Password'],1.65,3)}${rect(-1.55,-.45,1.55,.05,'fuchsia','fuchsia','10pt')}${label(-.55,-.25,'Continue','\\tiny\\bfseries')}${label(-.95,-1.05,'Continue as guest','\\tiny','muted')}`);
    case 'account':
      return phoneBase(`${topBar('Account')}${rect(-1.55,1.8,1.55,2.55,'surface','border','8pt')}${label(-1.25,2.2,'Name and email','\\tiny\\bfseries')}${rows(['My Tickets','Notifications','Language','Help','Privacy','Sign out','Delete account'],1.25,7)}${bottomNav(3)}`);
    case 'favorites':
      return phoneBase(`${topBar('Favorites')}${cards(['Saved destination','Saved destination','Saved destination'],2.1)}${bottomNav(1)}`);
    case 'payment':
      return phoneBase(`${topBar('Checkout')}${label(-1.45,2.45,'Secure payment','\\tiny\\bfseries')}${label(-1.45,2.1,'SAR 120.00','\\tiny','gold')}${rect(-1.55,1.25,1.55,1.72,'black','border','6pt')}${label(-.55,1.42,'Apple Pay','\\tiny\\bfseries')}${rows(['Name on card','Card number','MM/YY   CVC'],.75,3)}${rect(-1.55,-1.45,1.55,-.92,'blue','blue','8pt')}${label(-.5,-1.23,'Pay now','\\tiny\\bfseries')}`);
    case 'wallet':
      return phoneBase(`${topBar('Tickets')}${cards(['Ticket card + status','Ticket card + QR','Ticket card + validity'],2.1)}${bottomNav(2)}`);
    case 'qr':
      return phoneBase(`${topBar('Ticket')}${rect(-1.7,-3.1,1.7,1.9,'surface','border','12pt')}${label(-1.25,1.5,'Ticket title','\\tiny\\bfseries')}\\draw[fill=white,draw=border] (-.85,-.8) rectangle (.85,.9);\\draw[step=.22,black] (-.72,-.67) grid (.72,.77);${rect(-1.25,-2.38,1.25,-1.9,'bg','fuchsia','8pt')}${label(-.55,-2.18,'Refresh QR','\\tiny','fuchsia')}`);
    case 'scannerRole':
      return phoneBase(`${topBar('Scanner')}${label(-1.45,2.25,'Scanner staff','\\tiny\\bfseries')}${label(-1.45,1.88,'Validate visitor tickets','\\tiny','muted')}${rect(-1.55,-.35,1.55,.32,'fuchsia','fuchsia','10pt')}${label(-.6,-.1,'Scan ticket','\\tiny\\bfseries')}${label(-.32,-.85,'Sign out','\\tiny','muted')}`);
    case 'scanner':
      return phoneBase(`${topBar('Scan')}${rect(-1.7,-2.55,1.7,2.55,'black','border','4pt')}\\draw[blue,line width=1.2pt] (-.95,-.8) rectangle (.95,1.1);\\node[text=blue,font=\\tiny\\bfseries] at (0,-1.28) {Camera scan area};${rect(-1.4,-3.12,1.4,-2.72,'surface','border','8pt')}${label(-.35,-2.96,'Cancel','\\tiny')}`);
    case 'chat':
      return phoneBase(`${topBar('AI')}${rect(-1.55,1.72,.85,2.25,'surface','border','8pt')}${label(-1.35,1.92,'Welcome message','\\tiny')}${rect(-.35,.9,1.55,1.35,'fuchsia','fuchsia','8pt')}${label(-.18,1.05,'User question','\\tiny')}${rect(-1.55,.02,.85,.55,'surface','border','8pt')}${label(-1.35,.22,'Assistant reply','\\tiny')}${rows(['Suggestion chip','Suggestion chip'], -1.0, 2)}${rect(-1.65,-3.25,1.65,-2.75,'surface','border','12pt')}${label(-1.35,-3.05,'Ask me anything...','\\tiny','muted')}`);
    case 'essentials':
      return phoneBase(`${topBar('Essentials')}${label(-1.45,2.35,'Travel support','\\tiny\\bfseries')}${rows(['Emergency contacts','Tourism call center','My Booking','Useful apps','Travel guides','Weather'],1.75,6)}${bottomNav(3)}`);
    case 'links':
      return phoneBase(`${topBar('Useful apps')}${label(-1.45,2.35,'Intro text for this resource group.','\\tiny','muted')}${rows(['Visit Saudi','Nusuk','Tawakkalna','Weather service'],1.55,4)}`);
    case 'placeholder':
      return phoneBase(`${topBar('Route')}${label(-.95,.75,'Placeholder','\\small\\bfseries')}${label(-1.25,.25,'Unsupported route key','\\tiny','muted')}${bottomNav(0)}`);
    default:
      return phoneBase(`${topBar('Screen')}${rows(['Primary content','Action','Empty or error state'],2.1,3)}${bottomNav(0)}`);
  }
}

function calloutPanel(items) {
  const lines = ['\\textbf{Key elements}\\\\[5pt]', ...items.map((item) => `- ${tex(item)}\\\\[3pt]`)];
  return `
\\node[anchor=north west,text=textPrimary,fill=surface,draw=border,rounded corners=8pt,inner sep=12pt,text width=6.1cm,align=left,font=\\small] at ($(current page.center)+(2.15cm,2.72cm)$) {${lines.join('\n')}};
`;
}

function screenPage(screen, number) {
  return `
\\begin{tikzpicture}[remember picture,overlay]
${pageHeader(number, screen.title, screen.subtitle)}
\\begin{scope}[shift={($(current page.center)+(-3.6cm,-.2cm)$)}]
${screenContent(screen.template)}
\\end{scope}
${calloutPanel(screen.callouts)}
\\end{tikzpicture}
\\clearpage
`;
}

const preamble = String.raw`\documentclass[landscape]{article}
\usepackage[paperwidth=16in,paperheight=9in,margin=0in]{geometry}
\usepackage[T1]{fontenc}
\usepackage{helvet}
\renewcommand{\familydefault}{\sfdefault}
\usepackage{xcolor}
\usepackage{tikz}
\usetikzlibrary{arrows.meta,calc,positioning}
\pagestyle{empty}
\definecolor{bg}{HTML}{121212}
\definecolor{surface}{HTML}{1B1B1D}
\definecolor{elevated}{HTML}{25252A}
\definecolor{border}{HTML}{3A3A3F}
\definecolor{textPrimary}{HTML}{FFFFFF}
\definecolor{muted}{HTML}{B8B8C0}
\definecolor{fuchsia}{HTML}{9A158F}
\definecolor{gold}{HTML}{D8A94E}
\definecolor{blue}{HTML}{17A8FF}
\tikzset{
  flowNode/.style={rounded corners=9pt,draw=border,line width=1.1pt,fill=surface,text=textPrimary,align=center,text width=2.45cm,minimum width=2.75cm,minimum height=1.12cm,font=\sffamily\small},
  flowArrow/.style={-Latex,draw=blue,line width=1.2pt}
}
\begin{document}
`;

const pages = [];
let figureNumber = 1;
for (const flow of flows) pages.push(flowPage(flow, figureNumber++));
for (const screen of screens) pages.push(screenPage(screen, figureNumber++));

const latex = `${preamble}\n${pages.join('\n')}\n\\end{document}\n`;
const texPath = join(sourceDir, 'srs_figures.tex');
writeFileSync(texPath, latex, 'utf8');

const pdfPath = join(sourceDir, 'srs_figures.pdf');
if (existsSync(pdfPath)) rmSync(pdfPath);

const compile = spawnSync('pdflatex', [
  '-interaction=nonstopmode',
  '-halt-on-error',
  '-output-directory',
  sourceDir,
  texPath,
], { stdio: 'inherit' });

if (compile.status !== 0) {
  process.exit(compile.status ?? 1);
}

for (let i = 0; i < filenames.length; i += 1) {
  const targetNoExt = join(imageDir, filenames[i]);
  const targetPng = `${targetNoExt}.png`;
  if (existsSync(targetPng)) rmSync(targetPng);
  const exportResult = spawnSync('pdftoppm', [
    '-png',
    '-r',
    '180',
    '-f',
    String(i + 1),
    '-l',
    String(i + 1),
    '-singlefile',
    pdfPath,
    targetNoExt,
  ], { stdio: 'inherit' });
  if (exportResult.status !== 0) {
    process.exit(exportResult.status ?? 1);
  }
}

console.log(`Generated ${filenames.length} figures in ${imageDir}`);
