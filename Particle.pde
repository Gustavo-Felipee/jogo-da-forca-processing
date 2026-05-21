class Particle {
  float x, y;
  float vx, vy;
  float life;
  float maxLife;
  color col;
  float sz;
  boolean isConfetti;
  float rotation;
  float rotSpeed;

  color[] confettiColors = {
    #FFD700, #FF4455, #00E5CC, #9D4EDD, #FF9800, #4CAF50, #2196F3, #FF69B4
  };

  Particle(float x, float y, boolean confetti) {
    this.x = x;
    this.y = y;
    this.isConfetti = confetti;
    if (confetti) {
      vx = random(-5, 5);
      vy = random(-8, -2);
      sz = random(6, 14);
      col = confettiColors[int(random(confettiColors.length))];
      maxLife = random(80, 150);
    } else {
      vx = random(-3, 3);
      vy = random(-5, -1);
      sz = random(3, 8);
      col = color(255, random(150, 255), 0);
      maxLife = random(40, 80);
    }
    life = maxLife;
    rotation = random(TWO_PI);
    rotSpeed = random(-0.2, 0.2);
  }

  void update() {
    x += vx;
    vy += 0.18;
    y += vy;
    life--;
    rotation += rotSpeed;
    vx *= 0.99;
  }

  void display() {
    float alpha = map(life, 0, maxLife, 0, 220);
    pushMatrix();
    translate(x, y);
    rotate(rotation);
    noStroke();
    fill(red(col), green(col), blue(col), alpha);
    if (isConfetti) {
      rect(-sz / 2, -sz / 4, sz, sz / 2, 2);
    } else {
      ellipse(0, 0, sz, sz);
    }
    popMatrix();
  }

  boolean isDead() {
    return life <= 0;
  }
}
