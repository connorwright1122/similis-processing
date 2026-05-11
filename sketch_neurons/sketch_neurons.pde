ArrayList<Neuron> neurons = new ArrayList<Neuron>();
ArrayList<Connection> connections = new ArrayList<Connection>();

int numNeurons = 60;
int cellSize = 6;

void setup() {
  size(800, 600);
  
  // Create neurons
  for (int i = 0; i < numNeurons; i++) {
    neurons.add(new Neuron(random(width), random(height)));
  }
  
  // Connect nearest neighbors
  for (int i = 0; i < neurons.size(); i++) {
    Neuron a = neurons.get(i);
    
    ArrayList<Neuron> neighbors = new ArrayList<Neuron>();
    
    for (Neuron n : neurons) {
      if (n != a) neighbors.add(n);
    }
    
    // Sort by distance
    neighbors.sort((n1, n2) -> {
      float d1 = dist(a.x, a.y, n1.x, n1.y);
      float d2 = dist(a.x, a.y, n2.x, n2.y);
      return Float.compare(d1, d2);
    });
    
    // Connect to closest 3
    for (int k = 0; k < 3; k++) {
      connections.add(new Connection(a, neighbors.get(k)));
    }
  }
}

void draw() {
  drawVoronoiBackground();
  
  // Random firing
  if (random(1) < 0.04) {
    neurons.get(int(random(neurons.size()))).fire();
  }
  
  // Update connections
  for (Connection c : connections) {
    c.update();
    c.display();
  }
  
  // Update neurons
  for (Neuron n : neurons) {
    n.update();
    n.display();
  }
}

// ---------------- VORONOI BACKGROUND ----------------
void drawVoronoiBackground() {
  loadPixels();
  
  for (int x = 0; x < width; x += cellSize) {
    for (int y = 0; y < height; y += cellSize) {
      
      Neuron closest = neurons.get(0);
      float minDist = dist(x, y, closest.x, closest.y);
      
      for (Neuron n : neurons) {
        float d = dist(x, y, n.x, n.y);
        if (d < minDist) {
          minDist = d;
          closest = n;
        }
      }
      
      float nVal = noise(x * 0.01, y * 0.01, frameCount * 0.01);
      float brightness = map(minDist, 0, 150, 80, 10) + nVal * 40;
      
      float r = 20;
      float g = brightness;
      float b = 60 + closest.energy;
      
      for (int dx = 0; dx < cellSize; dx++) {
        for (int dy = 0; dy < cellSize; dy++) {
          //int px = (x + dx) + (y + dy) * width;
          //pixels[px] = color(r, g, b);
          int pxX = x + dx;
          int pxY = y + dy;
          
          // Prevent out-of-bounds access
          if (pxX < width && pxY < height) {
            int px = pxX + pxY * width;
            pixels[px] = color(r, g, b);
          }
        }
      }
    }
  }
  
  updatePixels();
}

// ---------------- NEURON ----------------
class Neuron {
  float x, y;
  float energy = 0;
  
  Neuron(float x, float y) {
    this.x = x;
    this.y = y;
  }
  
  void fire() {
    energy = 255;
    
    for (Connection c : connections) {
      if (c.a == this) c.trigger(this, c.b);
      if (c.b == this) c.trigger(this, c.a);
    }
  }
  
  void update() {
    energy *= 0.92;
  }
  
  void display() {
    noStroke();
    fill(150, 200 + energy, 255);
    ellipse(x, y, 6 + energy * 0.03, 6 + energy * 0.03);
  }
}

// ---------------- CONNECTION ----------------
class Connection {
  Neuron a, b;
  float pulse = 0;
  Neuron from, to;
  
  Connection(Neuron a, Neuron b) {
    this.a = a;
    this.b = b;
  }
  
  void trigger(Neuron fromNeuron, Neuron toNeuron) {
    if (random(1) < 0.6) {
      pulse = 0.01;
      from = fromNeuron;
      to = toNeuron;
    }
  }
  
  void update() {
    if (pulse > 0) {
      pulse += 0.08;
      
      if (pulse >= 1) {
        to.fire();
        pulse = 0;
      }
    }
  }
  
  void display() {
    stroke(40, 80);
    line(a.x, a.y, b.x, b.y);
    
    if (pulse > 0 && from != null) {
      float x = lerp(from.x, to.x, pulse);
      float y = lerp(from.y, to.y, pulse);
      
      noStroke();
      fill(255, 180, 80);
      ellipse(x, y, 4, 4);
    }
  }
}
