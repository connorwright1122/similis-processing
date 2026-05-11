ArrayList<PVector> sites = new ArrayList<PVector>();
ArrayList<Neuron> neurons = new ArrayList<Neuron>();
ArrayList<Connection> connections = new ArrayList<Connection>();

int numSites = 500;
int cellSize = 6;

void setup() {
  //size(800, 600);
  fullScreen();
  
  // Generate sites
  for (int i = 0; i < numSites; i++) {
    sites.add(new PVector(random(width), random(height)));
  }
  
  // Generate Voronoi vertices (neurons)
  for (int i = 0; i < sites.size(); i++) {
    PVector a = sites.get(i);
    
    ArrayList<PVector> neighbors = new ArrayList<PVector>();
    for (PVector p : sites) {
      if (p != a) neighbors.add(p);
    }
    
    neighbors.sort((p1, p2) -> {
      float d1 = dist(a.x, a.y, p1.x, p1.y);
      float d2 = dist(a.x, a.y, p2.x, p2.y);
      return Float.compare(d1, d2);
    });
    
    PVector b = neighbors.get(0);
    PVector c = neighbors.get(1);
    
    PVector center = circumcenter(a, b, c);
    
    if (center != null && inBounds(center)) {
      addNeuronIfUnique(center);
    }
  }
  
  // Connect neurons
  for (int i = 0; i < neurons.size(); i++) {
    for (int j = i + 1; j < neurons.size(); j++) {
      Neuron n1 = neurons.get(i);
      Neuron n2 = neurons.get(j);
      
      if (dist(n1.x, n1.y, n2.x, n2.y) < 80) {
        connections.add(new Connection(n1, n2));
      }
    }
  }
}

void draw() {
  drawVoronoiBackground();
  
  // Random firing
  if (random(1) < 0.04) {
    neurons.get(int(random(neurons.size()))).fire();
  }
  
  for (Connection c : connections) {
    c.update();
    c.display();
  }
  
  for (Neuron n : neurons) {
    n.update();
    n.display();
  }
}

// ---------------- BACKGROUND ----------------
void drawVoronoiBackground() {
  loadPixels();
  
  for (int x = 0; x < width; x += cellSize) {
    for (int y = 0; y < height; y += cellSize) {
      
      PVector closest = sites.get(0);
      float minDist = dist(x, y, closest.x, closest.y);
      
      for (PVector s : sites) {
        float d = dist(x, y, s.x, s.y);
        if (d < minDist) {
          minDist = d;
          closest = s;
        }
      }
      
      float nVal = noise(x * 0.01, y * 0.01, frameCount * 0.01);
      float brightness = map(minDist, 0, 150, 90, 10) + nVal * 10;
      
      for (int dx = 0; dx < cellSize && x + dx < width; dx++) {
        for (int dy = 0; dy < cellSize && y + dy < height; dy++) {
          int px = (x + dx) + (y + dy) * width;
          pixels[px] = color(brightness); // grayscale
        }
      }
    }
  }
  
  updatePixels();
}

// ---------------- NEURON ----------------
class Neuron {
  float x, y;
  float energy = 0;   // drives size
  float size = 0;
  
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
    energy *= 0.90;
    
    // Smooth size toward energy
    size = lerp(size, energy * 0.04, 0.3);
    
    // Snap to zero when very small (prevents tiny dots lingering)
    if (size < 0.1) size = 0;
  }
  
  void display() {
    if (size <= 0) return;
    
    noStroke();
    fill(255); // white
    ellipse(x, y, size, size);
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
    stroke(80); // gray lines
    line(a.x, a.y, b.x, b.y);
    
    if (pulse > 0 && from != null) {
      float x = lerp(from.x, to.x, pulse);
      float y = lerp(from.y, to.y, pulse);
      
      noStroke();
      fill(255);
      ellipse(x, y, 3, 3);
    }
  }
}

// ---------------- UTIL ----------------
PVector circumcenter(PVector A, PVector B, PVector C) {
  float D = 2 * (A.x*(B.y - C.y) + B.x*(C.y - A.y) + C.x*(A.y - B.y));
  
  if (abs(D) < 0.001) return null;
  
  float Ux = (
    (sq(A.x) + sq(A.y)) * (B.y - C.y) +
    (sq(B.x) + sq(B.y)) * (C.y - A.y) +
    (sq(C.x) + sq(C.y)) * (A.y - B.y)
  ) / D;
  
  float Uy = (
    (sq(A.x) + sq(A.y)) * (C.x - B.x) +
    (sq(B.x) + sq(B.y)) * (A.x - C.x) +
    (sq(C.x) + sq(C.y)) * (B.x - A.x)
  ) / D;
  
  return new PVector(Ux, Uy);
}

boolean inBounds(PVector p) {
  return p.x >= 0 && p.x < width && p.y >= 0 && p.y < height;
}

void addNeuronIfUnique(PVector p) {
  for (Neuron n : neurons) {
    if (dist(n.x, n.y, p.x, p.y) < 5) return;
  }
  neurons.add(new Neuron(p.x, p.y));
}
