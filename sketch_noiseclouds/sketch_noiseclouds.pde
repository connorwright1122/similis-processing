float zoff = 0;

void setup() {
  //size(800, 600);
  fullScreen();
  noStroke();
}

void draw() {
  loadPixels();

  float xoff = 0;

  for (int x = 0; x < width; x++) {
    float yoff = 0;

    for (int y = 0; y < height; y++) {

      float n = noise(xoff, yoff, zoff);

      // grayscale noise
      int bright = int(n * 255);

      // optional: more contrasty look
      //bright = (int)pow(map(bright, 0, 255, 0, 1), 1.5) * 255;

      pixels[x + y * width] = color(bright);

      yoff += 0.01;
    }

    xoff += 0.01;
  }

  updatePixels();

  zoff += 0.01;
}
