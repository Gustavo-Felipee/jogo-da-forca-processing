final int STATE_MENU     = 0;
final int STATE_CATEGORY = 1;
final int STATE_PLAYING  = 2;
final int STATE_WIN      = 3;
final int STATE_LOSE     = 4;

int gameState = STATE_MENU;

color BG_DARK      = #0D1117;
color BG_CARD      = #161B22;
color ACCENT_RED   = #FF4455;
color ACCENT_GOLD  = #FFD700;
color ACCENT_TEAL  = #00E5CC;
color ACCENT_PURPLE= #9D4EDD;
color TEXT_MAIN    = #E6EDF3;
color TEXT_DIM     = #6E7681;
color ROPE_COLOR   = #8B6914;
color WOOD_COLOR   = #5C3D11;
color BODY_COLOR   = #E0C097;
color OUTLINE_COL  = #FF4455;

WordDatabase[] databases;
int selectedCategory = 0;

String secretWord    = "";
String hint          = "";
char[] guessedLetters;
boolean[] revealed;
int wrongGuesses     = 0;
int maxWrong         = 6;
ArrayList<Character> usedLetters = new ArrayList<Character>();

float menuPulse  = 0;
float shakeMag   = 0;
float shakeDecay = 0.85;
float winAnim    = 0;
float loseAnim   = 0;
PFont titleFont;
PFont bodyFont;
PFont letterFont;

ArrayList<Particle> particles = new ArrayList<Particle>();

int totalWins  = 0;
int totalLoses = 0;

char lastKey = 0;

void setup() {
  size(900, 650);
  smooth(4);
  frameRate(60);
  titleFont  = createFont("Georgia", 52, true);
  bodyFont   = createFont("Verdana", 18, true);
  letterFont = createFont("Courier New", 22, true);
  initDatabases();
}

void draw() {
  background(BG_DARK);
  menuPulse += 0.04;
  drawStarfield();
  switch (gameState) {
    case STATE_MENU:     drawMenu();     break;
    case STATE_CATEGORY: drawCategory(); break;
    case STATE_PLAYING:  drawPlaying();  break;
    case STATE_WIN:      drawWin();      break;
    case STATE_LOSE:     drawLose();     break;
  }
  updateParticles();
}

void drawStarfield() {
  randomSeed(42);
  noStroke();
  for (int i = 0; i < 80; i++) {
    float x = random(width);
    float y = random(height);
    float sz = random(1, 2.5);
    float flicker = 0.5 + 0.5 * sin(menuPulse * random(0.5, 2) + random(TWO_PI));
    fill(255, 255, 255, 80 * flicker);
    ellipse(x, y, sz, sz);
  }
}

void drawMenu() {
  float glow = 0.6 + 0.4 * sin(menuPulse);
  stroke(ROPE_COLOR, 120);
  strokeWeight(2);
  float ropeY = 90;
  for (int i = 0; i < width; i += 4) {
    float ry = ropeY + 4 * sin((i * 0.03) + menuPulse * 0.5);
    point(i, ry);
  }
  textFont(titleFont);
  textAlign(CENTER, CENTER);
  fill(0, 0, 0, 120);
  textSize(62);
  text("JOGO DA FORCA", width / 2 + 3, 180 + 3);
  fill(ACCENT_GOLD, 255 * glow);
  text("JOGO DA FORCA", width / 2, 180);
  textFont(bodyFont);
  textSize(15);
  fill(ACCENT_TEAL, 180);
  text("ADIVINHE A PALAVRA ANTES DO BONECO SER ENFORCADO", width / 2, 230);
  drawHangmanPreview(width / 2, 330, 3);
  float bx = width / 2 - 130;
  float by = 460;
  float bw = 260;
  float bh = 55;
  boolean overPlay = mouseX > bx && mouseX < bx + bw && mouseY > by && mouseY < by + bh;
  drawButton(bx, by, bw, bh, "▶  JOGAR", overPlay, ACCENT_TEAL);
  textFont(bodyFont);
  textSize(14);
  fill(TEXT_DIM);
  textAlign(CENTER, CENTER);
  text("Vitórias: " + totalWins + "   |   Derrotas: " + totalLoses, width / 2, 540);
  textSize(11);
  fill(TEXT_DIM, 100);
  textAlign(RIGHT, BOTTOM);
  text("Processing Hangman v1.0", width - 15, height - 10);
}

void drawCategory() {
  textFont(titleFont);
  textAlign(CENTER, CENTER);
  textSize(36);
  fill(ACCENT_GOLD);
  text("ESCOLHA UMA CATEGORIA", width / 2, 70);
  textFont(bodyFont);
  textSize(14);
  fill(TEXT_DIM);
  text("Clique em uma categoria para começar o jogo", width / 2, 110);
  int cols = 3;
  float cw = 230;
  float ch = 130;
  float marginX = (width - cols * cw - (cols - 1) * 20) / 2;
  float marginY = 145;
  float gap = 20;
  for (int i = 0; i < databases.length; i++) {
    int col = i % cols;
    int row = i / cols;
    float cx = marginX + col * (cw + gap);
    float cy = marginY + row * (ch + gap);
    boolean over = mouseX > cx && mouseX < cx + cw && mouseY > cy && mouseY < cy + ch;
    drawCategoryCard(cx, cy, cw, ch, databases[i], over);
  }
  boolean overBack = mouseX > 20 && mouseX < 120 && mouseY > height - 60 && mouseY < height - 15;
  drawButton(20, height - 60, 100, 40, "◀ Voltar", overBack, TEXT_DIM);
}

void drawCategoryCard(float x, float y, float w, float h, WordDatabase db, boolean hover) {
  fill(0, 0, 0, 60);
  noStroke();
  rect(x + 4, y + 4, w, h, 14);
  color cardBg = hover ? db.cardColor : BG_CARD;
  fill(cardBg);
  stroke(hover ? db.cardColor : color(50, 55, 65));
  strokeWeight(hover ? 2 : 1);
  rect(x, y, w, h, 12);
  textAlign(CENTER, CENTER);
  textSize(36);
  fill(255);
  text(db.emoji, x + w / 2, y + h * 0.38);
  textFont(bodyFont);
  textSize(16);
  fill(hover ? #0D1117 : TEXT_MAIN);
  text(db.name, x + w / 2, y + h * 0.68);
  textSize(11);
  fill(hover ? color(30, 30, 40, 200) : TEXT_DIM);
  text(db.words.length + " palavras", x + w / 2, y + h * 0.85);
}

void drawPlaying() {
  float shakeX = shakeMag * random(-1, 1);
  float shakeY = shakeMag * random(-0.5, 0.5);
  shakeMag *= shakeDecay;
  pushMatrix();
  translate(shakeX, shakeY);
  drawGamePanel(20, 20, 380, 440);
  drawGallows(210, 420, wrongGuesses);
  drawBadge(20, 470, 380, 40, databases[selectedCategory]);
  drawWordArea(420, 20, 460, 200);
  drawKeyboard(420, 250, 460, 210);
  drawGuessCounter(420, 470, 460, 40);
  popMatrix();
  drawTopBar();
}

void drawGamePanel(float x, float y, float w, float h) {
  fill(BG_CARD);
  stroke(color(40, 45, 55));
  strokeWeight(1);
  rect(x, y, w, h, 12);
}

void drawTopBar() {
  fill(BG_CARD);
  noStroke();
  rect(0, 0, width, 18);
  stroke(color(40, 45, 55));
  strokeWeight(1);
  line(0, 18, width, 18);
  textFont(bodyFont);
  textSize(11);
  textAlign(LEFT, CENTER);
  fill(TEXT_DIM);
  text("JOGO DA FORCA", 15, 9);
  textAlign(RIGHT, CENTER);
  fill(ACCENT_TEAL);
  text("✦ " + totalWins + " vitórias", width - 15, 9);
}

void drawGallows(float cx, float baseY, int wrongs) {
  strokeWeight(5);
  stroke(WOOD_COLOR);
  noFill();
  line(cx - 80, baseY, cx + 80, baseY);
  line(cx - 40, baseY, cx - 40, baseY - 280);
  line(cx - 40, baseY - 280, cx + 30, baseY - 280);
  strokeWeight(3);
  stroke(WOOD_COLOR, 160);
  line(cx - 40, baseY - 240, cx - 10, baseY - 280);
  strokeWeight(3);
  stroke(ROPE_COLOR);
  line(cx + 30, baseY - 280, cx + 30, baseY - 230);
  strokeWeight(2.5);
  stroke(BODY_COLOR);
  float hx = cx + 30;
  float hy = baseY - 230;
  if (wrongs >= 1) {
    strokeWeight(3);
    stroke(BODY_COLOR);
    ellipse(hx, hy + 20, 38, 38);
    fill(BODY_COLOR);
    noStroke();
    ellipse(hx - 7, hy + 15, 5, 5);
    ellipse(hx + 7, hy + 15, 5, 5);
    noFill();
    stroke(BODY_COLOR);
    strokeWeight(2);
    arc(hx, hy + 27, 16, 10, 0, PI);
  }
  if (wrongs >= 2) {
    strokeWeight(3);
    stroke(BODY_COLOR);
    line(hx, hy + 39, hx, hy + 100);
  }
  if (wrongs >= 3) {
    strokeWeight(3);
    stroke(BODY_COLOR);
    line(hx, hy + 55, hx - 32, hy + 85);
  }
  if (wrongs >= 4) {
    strokeWeight(3);
    stroke(BODY_COLOR);
    line(hx, hy + 55, hx + 32, hy + 85);
  }
  if (wrongs >= 5) {
    strokeWeight(3);
    stroke(BODY_COLOR);
    line(hx, hy + 100, hx - 28, hy + 145);
  }
  if (wrongs >= 6) {
    strokeWeight(3);
    stroke(ACCENT_RED);
    line(hx, hy + 100, hx + 28, hy + 145);
    stroke(ACCENT_RED);
    strokeWeight(2);
    line(hx - 10, hy + 12, hx - 4, hy + 18);
    line(hx - 4, hy + 12, hx - 10, hy + 18);
    line(hx + 4, hy + 12, hx + 10, hy + 18);
    line(hx + 10, hy + 12, hx + 4, hy + 18);
  }
}

void drawHangmanPreview(float cx, float cy, int wrongs) {
  pushMatrix();
  translate(cx, cy);
  scale(0.45);
  drawGallows(0, 100, wrongs);
  popMatrix();
}

void drawWordArea(float x, float y, float w, float h) {
  fill(BG_CARD);
  stroke(color(40, 45, 55));
  strokeWeight(1);
  rect(x, y, w, h, 12);
  if (hint != null && hint.length() > 0) {
    textFont(bodyFont);
    textSize(12);
    fill(ACCENT_TEAL, 180);
    textAlign(LEFT, TOP);
    text("💡 " + hint, x + 15, y + 14);
  }
  int len = secretWord.length();
  float letterSpacing = min(38, (w - 40) / len);
  float startX = x + w / 2 - (len * letterSpacing) / 2 + letterSpacing / 2;
  float lY = y + h / 2 + 15;
  textFont(letterFont);
  textSize(24);
  textAlign(CENTER, BOTTOM);
  for (int i = 0; i < len; i++) {
    float lx = startX + i * letterSpacing;
    char c = secretWord.charAt(i);
    if (c == ' ') {
      stroke(TEXT_DIM, 50);
      strokeWeight(1);
      line(lx - letterSpacing * 0.3, lY + 2, lx + letterSpacing * 0.3, lY + 2);
      continue;
    }
    stroke(revealed[i] ? ACCENT_TEAL : TEXT_DIM);
    strokeWeight(revealed[i] ? 2 : 1);
    line(lx - letterSpacing * 0.38, lY + 2, lx + letterSpacing * 0.38, lY + 2);
    if (revealed[i]) {
      fill(ACCENT_GOLD);
      noStroke();
      text(str(c).toUpperCase(), lx, lY);
    }
  }
  int remaining = 0;
  for (int i = 0; i < len; i++) {
    if (!revealed[i] && secretWord.charAt(i) != ' ') remaining++;
  }
  textFont(bodyFont);
  textSize(11);
  fill(TEXT_DIM);
  textAlign(RIGHT, BOTTOM);
  text(remaining + " letras restantes", x + w - 12, y + h - 8);
}

String[] keyRows = {"QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"};

void drawKeyboard(float x, float y, float w, float h) {
  fill(BG_CARD);
  stroke(color(40, 45, 55));
  strokeWeight(1);
  rect(x, y, w, h, 12);
  float kw = 36;
  float kh = 36;
  float gap = 5;
  textFont(letterFont);
  textAlign(CENTER, CENTER);
  for (int row = 0; row < keyRows.length; row++) {
    String keys = keyRows[row];
    float rowWidth = keys.length() * (kw + gap) - gap;
    float rx = x + w / 2 - rowWidth / 2;
    float ry = y + 18 + row * (kh + gap + 2);
    for (int col = 0; col < keys.length(); col++) {
      char c = keys.charAt(col);
      float kx = rx + col * (kw + gap);
      float ky = ry;
      boolean used = usedLetters.contains(c);
      boolean correct = used && secretWord.toUpperCase().indexOf(c) >= 0;
      boolean wrong   = used && !correct;
      boolean overKey = !used && mouseX > kx && mouseX < kx + kw && mouseY > ky && mouseY < ky + kh;
      if (correct) {
        fill(ACCENT_TEAL, 220);
        stroke(ACCENT_TEAL);
      } else if (wrong) {
        fill(ACCENT_RED, 60);
        stroke(ACCENT_RED, 100);
      } else if (overKey) {
        fill(ACCENT_GOLD, 200);
        stroke(ACCENT_GOLD);
      } else {
        fill(color(30, 35, 45));
        stroke(color(55, 60, 72));
      }
      strokeWeight(1.5);
      rect(kx, ky, kw, kh, 6);
      if (correct) {
        fill(BG_DARK);
      } else if (wrong) {
        fill(TEXT_DIM, 100);
      } else {
        fill(TEXT_MAIN);
      }
      textSize(15);
      text(str(c), kx + kw / 2, ky + kh / 2 + 1);
    }
  }
}

void drawBadge(float x, float y, float w, float h, WordDatabase db) {
  fill(db.cardColor, 180);
  stroke(db.cardColor);
  strokeWeight(1);
  rect(x, y, w, h, 8);
  textFont(bodyFont);
  textSize(14);
  fill(BG_DARK);
  textAlign(CENTER, CENTER);
  text(db.emoji + "  " + db.name.toUpperCase(), x + w / 2, y + h / 2);
}

void drawGuessCounter(float x, float y, float w, float h) {
  fill(BG_CARD);
  stroke(color(40, 45, 55));
  strokeWeight(1);
  rect(x, y, w, h, 8);
  textFont(bodyFont);
  textSize(13);
  textAlign(LEFT, CENTER);
  fill(TEXT_DIM);
  text("Erros:", x + 15, y + h / 2);
  for (int i = 0; i < maxWrong; i++) {
    float cx = x + 80 + i * 36;
    float cy = y + h / 2;
    if (i < wrongGuesses) {
      fill(ACCENT_RED);
      stroke(ACCENT_RED);
    } else {
      fill(color(40, 45, 55));
      stroke(color(60, 65, 75));
    }
    strokeWeight(1.5);
    ellipse(cx, cy, 20, 20);
    if (i < wrongGuesses) {
      fill(BG_DARK);
      noStroke();
      textSize(11);
      textAlign(CENTER, CENTER);
      text("✕", cx, cy + 1);
    }
  }
  textFont(bodyFont);
  textSize(13);
  textAlign(RIGHT, CENTER);
  fill(wrongGuesses >= 4 ? ACCENT_RED : TEXT_DIM);
  text(wrongGuesses + " / " + maxWrong, x + w - 15, y + h / 2);
}

void drawWin() {
  winAnim = min(winAnim + 0.05, 1.0);
  if (frameCount % 3 == 0) {
    for (int i = 0; i < 3; i++) {
      particles.add(new Particle(random(width), -10, true));
    }
  }
  float alpha = winAnim * 255;
  textFont(titleFont);
  textAlign(CENTER, CENTER);
  textSize(72 + 8 * sin(menuPulse));
  fill(ACCENT_GOLD, alpha);
  text("PARABÉNS!", width / 2, height / 2 - 120);
  textFont(letterFont);
  textSize(42);
  fill(ACCENT_TEAL, alpha);
  text(secretWord.toUpperCase(), width / 2, height / 2 - 20);
  textFont(bodyFont);
  textSize(16);
  fill(TEXT_DIM, alpha);
  text("Você adivinhou a palavra com " + wrongGuesses + " erro(s)!", width / 2, height / 2 + 50);
  for (int i = 0; i < 3; i++) {
    float starX = width / 2 - 80 + i * 80;
    float starY = height / 2 + 100;
    boolean lit = (maxWrong - wrongGuesses) >= (3 - i);
    drawStar(starX, starY, 25, 12, lit);
  }
  float bx = width / 2 - 130;
  float by = height / 2 + 160;
  boolean over = mouseX > bx && mouseX < bx + 260 && mouseY > by && mouseY < by + 50;
  drawButton(bx, by, 260, 50, "↺  JOGAR NOVAMENTE", over, ACCENT_TEAL);
  float bx2 = width / 2 - 60;
  float by2 = height / 2 + 225;
  boolean over2 = mouseX > bx2 && mouseX < bx2 + 120 && mouseY > by2 && mouseY < by2 + 40;
  drawButton(bx2, by2, 120, 40, "◀ Menu", over2, TEXT_DIM);
}

void drawLose() {
  loseAnim = min(loseAnim + 0.05, 1.0);
  float alpha = loseAnim * 255;
  drawGallows(width / 2, height / 2 + 60, 6);
  textFont(titleFont);
  textAlign(CENTER, CENTER);
  textSize(58);
  fill(ACCENT_RED, alpha);
  text("GAME OVER", width / 2, 100);
  textFont(bodyFont);
  textSize(16);
  fill(TEXT_DIM, alpha);
  text("A palavra era:", width / 2, 160);
  textFont(letterFont);
  textSize(36);
  fill(ACCENT_GOLD, alpha);
  text(secretWord.toUpperCase(), width / 2, 200);
  float bx = width / 2 - 130;
  float by = height - 130;
  boolean over = mouseX > bx && mouseX < bx + 260 && mouseY > by && mouseY < by + 50;
  drawButton(bx, by, 260, 50, "↺  TENTAR NOVAMENTE", over, ACCENT_RED);
  float bx2 = width / 2 - 60;
  float by2 = height - 65;
  boolean over2 = mouseX > bx2 && mouseX < bx2 + 120 && mouseY > by2 && mouseY < by2 + 40;
  drawButton(bx2, by2, 120, 40, "◀ Menu", over2, TEXT_DIM);
}

void drawButton(float x, float y, float w, float h, String label, boolean hover, color col) {
  fill(hover ? col : color(red(col), green(col), blue(col), 40));
  stroke(col);
  strokeWeight(hover ? 2 : 1);
  rect(x, y, w, h, 10);
  textFont(bodyFont);
  textSize(15);
  fill(hover ? BG_DARK : col);
  textAlign(CENTER, CENTER);
  text(label, x + w / 2, y + h / 2);
}

void drawStar(float cx, float cy, float outerR, float innerR, boolean lit) {
  int points = 5;
  fill(lit ? ACCENT_GOLD : color(50, 55, 65));
  stroke(lit ? ACCENT_GOLD : color(70));
  strokeWeight(1);
  beginShape();
  for (int i = 0; i < points * 2; i++) {
    float angle = map(i, 0, points * 2, -HALF_PI, TWO_PI - HALF_PI);
    float r = (i % 2 == 0) ? outerR : innerR;
    vertex(cx + r * cos(angle), cy + r * sin(angle));
  }
  endShape(CLOSE);
}

void updateParticles() {
  for (int i = particles.size() - 1; i >= 0; i--) {
    Particle p = particles.get(i);
    p.update();
    p.display();
    if (p.isDead()) particles.remove(i);
  }
}

void mousePressed() {
  switch (gameState) {
    case STATE_MENU:
      float bx = width / 2 - 130;
      float by = 460;
      if (mouseX > bx && mouseX < bx + 260 && mouseY > by && mouseY < by + 55) {
        gameState = STATE_CATEGORY;
      }
      break;
    case STATE_CATEGORY:
      int cols = 3;
      float cw = 230, ch = 130;
      float marginX = (width - cols * cw - (cols - 1) * 20) / 2;
      float marginY = 145, gap = 20;
      for (int i = 0; i < databases.length; i++) {
        int col = i % cols;
        int row = i / cols;
        float cx = marginX + col * (cw + gap);
        float cy = marginY + row * (ch + gap);
        if (mouseX > cx && mouseX < cx + cw && mouseY > cy && mouseY < cy + ch) {
          selectedCategory = i;
          startGame();
          gameState = STATE_PLAYING;
        }
      }
      if (mouseX > 20 && mouseX < 120 && mouseY > height - 60 && mouseY < height - 15) {
        gameState = STATE_MENU;
      }
      break;
    case STATE_PLAYING:
      checkKeyboardClick();
      break;
    case STATE_WIN:
      float bx2 = width / 2 - 130, by2 = height / 2 + 160;
      if (mouseX > bx2 && mouseX < bx2 + 260 && mouseY > by2 && mouseY < by2 + 50) {
        gameState = STATE_CATEGORY;
      }
      float bx3 = width / 2 - 60, by3 = height / 2 + 225;
      if (mouseX > bx3 && mouseX < bx3 + 120 && mouseY > by3 && mouseY < by3 + 40) {
        gameState = STATE_MENU;
      }
      break;
    case STATE_LOSE:
      float bx4 = width / 2 - 130, by4 = height - 130;
      if (mouseX > bx4 && mouseX < bx4 + 260 && mouseY > by4 && mouseY < by4 + 50) {
        gameState = STATE_CATEGORY;
      }
      float bx5 = width / 2 - 60, by5 = height - 65;
      if (mouseX > bx5 && mouseX < bx5 + 120 && mouseY > by5 && mouseY < by5 + 40) {
        gameState = STATE_MENU;
      }
      break;
  }
}

void checkKeyboardClick() {
  float kw = 36, kh = 36, gap = 5;
  float startX = 420;
  float startY = 250;
  float panelW = 460;
  for (int row = 0; row < keyRows.length; row++) {
    String keys = keyRows[row];
    float rowWidth = keys.length() * (kw + gap) - gap;
    float rx = startX + panelW / 2 - rowWidth / 2;
    float ry = startY + 18 + row * (kh + gap + 2);
    for (int col = 0; col < keys.length(); col++) {
      char c = keys.charAt(col);
      float kx = rx + col * (kw + gap);
      float ky = ry;
      if (mouseX > kx && mouseX < kx + kw && mouseY > ky && mouseY < ky + kh) {
        if (!usedLetters.contains(c)) guessLetter(c);
      }
    }
  }
}

void keyPressed() {
  if (gameState == STATE_PLAYING) {
    if (key >= 'a' && key <= 'z') {
      char c = Character.toUpperCase(key);
      if (!usedLetters.contains(c)) guessLetter(c);
    } else if (key >= 'A' && key <= 'Z') {
      if (!usedLetters.contains(key)) guessLetter(key);
    }
  }
}

void startGame() {
  WordDatabase db = databases[selectedCategory];
  int idx = int(random(db.words.length));
  String[] entry = db.words[idx];
  secretWord = entry[0].toUpperCase();
  hint = entry.length > 1 ? entry[1] : "";
  guessedLetters = new char[secretWord.length()];
  revealed = new boolean[secretWord.length()];
  for (int i = 0; i < secretWord.length(); i++) {
    if (secretWord.charAt(i) == ' ') revealed[i] = true;
  }
  wrongGuesses = 0;
  usedLetters.clear();
  particles.clear();
  winAnim = 0;
  loseAnim = 0;
}

void guessLetter(char c) {
  usedLetters.add(c);
  boolean found = false;
  for (int i = 0; i < secretWord.length(); i++) {
    if (secretWord.charAt(i) == c) {
      revealed[i] = true;
      found = true;
    }
  }
  if (!found) {
    wrongGuesses++;
    shakeMag = 8;
  }
  checkGameState();
}

void checkGameState() {
  boolean allRevealed = true;
  for (boolean r : revealed) {
    if (!r) { allRevealed = false; break; }
  }
  if (allRevealed) {
    totalWins++;
    gameState = STATE_WIN;
    winAnim = 0;
    spawnWinParticles();
  } else if (wrongGuesses >= maxWrong) {
    totalLoses++;
    gameState = STATE_LOSE;
    loseAnim = 0;
  }
}

void spawnWinParticles() {
  for (int i = 0; i < 60; i++) {
    particles.add(new Particle(random(width), random(height), true));
  }
}

void initDatabases() {
  databases = new WordDatabase[6];

  databases[0] = new WordDatabase("Frutas", "🍎", #4CAF50,
    new String[][]{
      {"MANGA",      "Fruta tropical amarela ou verde"},
      {"ABACAXI",    "Fruta com espinhos e coroa"},
      {"MORANGO",    "Fruta vermelha e pequena"},
      {"MELANCIA",   "Fruta grande, verde por fora e vermelha por dentro"},
      {"MAMAO",      "Fruta laranja tropical"},
      {"BANANA",     "Fruta amarela em forma de lua"},
      {"LARANJA",    "Fruta cítrica de cor homônima"},
      {"UVA",        "Fruta em cacho, roxa ou verde"},
      {"ABACATE",    "Fruta verde com polpa cremosa"},
      {"GOIABA",     "Fruta rosa por dentro, típica do Brasil"},
      {"CAJU",       "Fruta símbolo do Nordeste"},
      {"MARACUJA",   "Fruta da paixão"},
      {"COCO",       "Fruta com água dentro"},
      {"LICHIA",     "Fruta asiática de casca rugosa"},
      {"KIWI",       "Fruta marrom por fora e verde por dentro"},
      {"PERA",       "Fruta em formato de sino"},
      {"AMEIXA",     "Fruta roxa ou amarela, pequena"},
      {"PITANGA",    "Fruta nativa do Brasil, vermelha"},
      {"JABUTICABA", "Fruta que nasce no tronco da árvore"},
      {"CUPUACU",    "Fruta amazônica"},
    }
  );

  databases[1] = new WordDatabase("Animais", "🦁", #FF9800,
    new String[][]{
      {"ONCA",        "Felino símbolo do Brasil"},
      {"TUCANO",      "Ave com bico enorme e colorido"},
      {"CAPIVARA",    "Maior roedor do mundo"},
      {"BOTO",        "Golfinho rosa da Amazônia"},
      {"TAMANDUÁ",    "Animal que come formigas"},
      {"LOBO GUARA",  "Canídeo das savanas brasileiras"},
      {"ARAARA",      "Papagaio colorido grande"},
      {"MICO LEÃO",   "Primata ameaçado de extinção"},
      {"TARTARUGA",   "Réptil com casco duro"},
      {"JABOTI",      "Tartaruga terrestre"},
      {"PIRARUCU",    "Peixe gigante amazônico"},
      {"PIRANHA",     "Peixe carnívoro do rio"},
      {"JAGUAR",      "Grande felino das Américas"},
      {"GUARIBA",     "Macaco barulhento"},
      {"ANTA",        "Maior mamífero terrestre da América do Sul"},
      {"TATU",        "Animal com armadura"},
      {"CANGURU",     "Marsupial saltador australiano"},
      {"PINGUIM",     "Ave que não voa e nada"},
      {"ALBATROZE",   "Ave marinha de asas enormes"},
      {"ORNITORRINCO","Mamífero que bota ovos"},
    }
  );

  databases[2] = new WordDatabase("Países", "🌍", #2196F3,
    new String[][]{
      {"BRASIL",      "País do carnaval e da Copa do Mundo"},
      {"ARGENTINA",   "País do tango e do futebol"},
      {"PORTUGAL",    "País que colonizou o Brasil"},
      {"JAPÃO",       "Terra do sol nascente"},
      {"CHINA",       "País mais populoso do mundo"},
      {"RUSSIA",      "Maior país do mundo em área"},
      {"INDIA",       "País dos elefantes e do curry"},
      {"AUSTRALIA",   "País continente do Pacífico"},
      {"CANADA",      "País do xarope de bordo"},
      {"MEXICO",      "País das pirâmides maias"},
      {"FRANCA",      "País da Torre Eiffel"},
      {"ITALIA",      "País do macarrão e da pizza"},
      {"ESPANHA",     "País do flamenco e da paella"},
      {"ALEMANHA",    "País de Beethoven e Einstein"},
      {"NORUEGA",     "País dos fiordes"},
      {"EGITO",       "País das pirâmides e do Nilo"},
      {"QUENIA",      "País das savanas africanas"},
      {"COLOMBIA",    "País do café e das orquídeas"},
      {"PERU",        "País de Machu Picchu"},
      {"CHILE",       "País mais comprido do mundo"},
    }
  );

  databases[3] = new WordDatabase("Cidades", "🏙️", #9C27B0,
    new String[][]{
      {"SAO PAULO",     "Maior metrópole do Brasil"},
      {"RIO DE JANEIRO","Cidade Maravilhosa"},
      {"FORTALEZA",     "Capital do Ceará"},
      {"SALVADOR",      "Cidade do axé"},
      {"MANAUS",        "Cidade no coração da Amazônia"},
      {"BRASILIA",      "Capital federal do Brasil"},
      {"RECIFE",        "Veneza Brasileira"},
      {"CURITIBA",      "Cidade modelo do sul do Brasil"},
      {"BELEM",         "Porta de entrada da Amazônia"},
      {"MACEIO",        "Capital das lagoas"},
      {"NATAL",         "Cidade do sol poente"},
      {"FLORIANOPOLIS", "Ilha da Magia"},
      {"PORTO ALEGRE",  "Cidade dos gaúchos"},
      {"GOIANIA",       "Cidade planejada do Cerrado"},
      {"TERESINA",      "Capital do Piauí"},
      {"LONDRINA",      "Capital do Norte Pioneiro"},
      {"CAMPINAS",      "Capital do interior paulista"},
      {"JOINVILLE",     "Maior cidade de Santa Catarina"},
      {"UBERLANDIA",    "Cidade do Triângulo Mineiro"},
      {"ARACAJU",       "Capital mais jovem do Brasil"},
    }
  );

  databases[4] = new WordDatabase("Esportes", "⚽", #F44336,
    new String[][]{
      {"FUTEBOL",       "Esporte mais popular do Brasil"},
      {"VOLEIBOL",      "Esporte com rede e seis jogadores"},
      {"BASQUETEBOL",   "Esporte com cesta e bola laranja"},
      {"NATACAO",       "Esporte praticado na água"},
      {"ATLETISMO",     "Corrida, salto e lançamento"},
      {"JUDÔ",          "Arte marcial japonesa"},
      {"CAPOEIRA",      "Arte marcial brasileira"},
      {"SURF",          "Esporte nas ondas do mar"},
      {"TENNIS",        "Esporte com raquete e rede"},
      {"GINASTICA",     "Esporte de equilíbrio e flexibilidade"},
      {"CICLISMO",      "Esporte sobre duas rodas"},
      {"REMO",          "Esporte sobre a água com remos"},
      {"BOXE",          "Luta com luvas"},
      {"ESGRIMA",       "Esporte com espadas"},
      {"POLO AQUATICO", "Futebol na piscina"},
      {"HIPISMO",       "Esporte com cavalos"},
      {"TRIATLO",       "Três modalidades em uma"},
      {"HANDBALL",      "Jogo das mãos"},
      {"RUGBY",         "Futebol oval"},
      {"BADMINTON",     "Esporte com peteca e raquete"},
    }
  );

  databases[5] = new WordDatabase("Tecnologia", "💻", #00BCD4,
    new String[][]{
      {"ALGORITMO",    "Conjunto de instruções para resolver um problema"},
      {"INTERNET",     "Rede mundial de computadores"},
      {"PROGRAMACAO",  "Arte de criar softwares"},
      {"INTELIGENCIA", "Capacidade de aprender e resolver problemas"},
      {"SMARTPHONE",   "Telefone inteligente"},
      {"BLOCKCHAIN",   "Tecnologia de registro distribuído"},
      {"NUVEM",        "Armazenamento remoto de dados"},
      {"BANCO DE DADOS","Sistema para armazenar informações"},
      {"CODIGO FONTE", "Texto escrito pelo programador"},
      {"COMPILADOR",   "Transforma código em executável"},
      {"REDES NEURAIS","Inspiradas no cérebro humano"},
      {"CRIPTOGRAFIA", "Ciência de codificar mensagens"},
      {"SERVIDOR",     "Computador que fornece serviços"},
      {"PROTOCOLO",    "Regras de comunicação em rede"},
      {"FIREWALL",     "Barreira de segurança na rede"},
      {"HARDWARE",     "Parte física do computador"},
      {"SOFTWARE",     "Parte lógica do computador"},
      {"PIXEL",        "Menor unidade de uma imagem"},
      {"MEMORIA RAM",  "Memória de acesso rápido"},
      {"PROCESSADOR",  "Cérebro do computador"},
    }
  );
}
