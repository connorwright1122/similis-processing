void setup() {
  //size(800, 600);
  fullScreen();
  noStroke();
}

void draw() {
  loadPixels();

  for (int i = 0; i < pixels.length; i++) {
    int v = (int)random(255);
    pixels[i] = color(v);
    
    //int r = (int)random(255);
    //int g = (int)random(255);
    //int b = (int)random(255);
    //pixels[i] = color(r, g, b);
  }

  updatePixels();
}
