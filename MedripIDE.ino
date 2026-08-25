#include <WiFi.h>
#include <FirebaseESP32.h>
#include <HX711.h>
#include <ESP32Servo.h>
#include <OneWire.h>
#include <DallasTemperature.h>

// ================= WIFI =================
#define WIFI_SSID "Nothing Phone (3a)_1484"
#define WIFI_PASSWORD "12345678"

// ================= FIREBASE =================
#define FIREBASE_HOST "meddrip18-default-rtdb.asia-southeast1.firebasedatabase.app"
#define FIREBASE_AUTH "B4V4tMFFQeLEpTveBpVK6NddmumNUmadUH9jycXJ"

#define DEVICE_ID "ESP001"

// ================= PINS =================
#define SERVO_PIN 12
#define BUZZER_PIN 13
#define IR_SENSOR_PIN 14
#define HX711_DT 19
#define HX711_SCK 18
#define TEMP_PIN 4

// ================= OBJECTS =================
FirebaseData fbdo;
FirebaseConfig config;
FirebaseAuth auth;

HX711 scale;
Servo valve;

OneWire oneWire(TEMP_PIN);
DallasTemperature sensors(&oneWire);

// ================= VARIABLES =================
float weight = 0;
float prevWeight = 0;
float dripRate = 0;
float temperature = 0;

bool fluidPresent = true;

String mode = "AUTO";

float minFlow = 25;
float maxFlow = 80;

// ================= SETUP =================
void setup() {
  Serial.begin(115200);

  pinMode(BUZZER_PIN, OUTPUT);
  pinMode(IR_SENSOR_PIN, INPUT);

  valve.attach(SERVO_PIN);
  valve.write(90);

  scale.begin(HX711_DT, HX711_SCK);
  scale.set_scale(420.0);   // 🔥 Replace after calibration
  scale.tare();

  sensors.begin();

  connectWiFi();
  setupFirebase();

  Serial.println("SYSTEM READY");
}

// ================= LOOP =================
void loop() {

  readSensors();
  calculateDripRate();
  readFirebase();
  controlValve();
  checkAlerts();
  sendData();

  delay(2000);
}

// ================= WIFI =================
void connectWiFi() {
  WiFi.begin(WIFI_SSID, WIFI_PASSWORD);

  while (WiFi.status() != WL_CONNECTED) {
    delay(500);
    Serial.print(".");
  }

  Serial.println("\nWiFi Connected");
}

// ================= FIREBASE =================
void setupFirebase() {
  config.host = FIREBASE_HOST;
  config.signer.tokens.legacy_token = FIREBASE_AUTH;

  Firebase.begin(&config, &auth);
  Firebase.reconnectWiFi(true);
}

// ================= SENSOR =================
float readStableWeight() {
  float sum = 0;

  for (int i = 0; i < 10; i++) {
    sum += scale.get_units();
    delay(5);
  }

  return sum / 10.0;
}

void readSensors() {

  if (scale.is_ready()) {
    prevWeight = weight;
    weight = readStableWeight();
    if (weight < 0) weight = 0;
  }

  fluidPresent = !digitalRead(IR_SENSOR_PIN);

  sensors.requestTemperatures();
  temperature = sensors.getTempCByIndex(0);

  Serial.print("Weight: ");
  Serial.println(weight);

  Serial.print("Temp: ");
  Serial.println(temperature);
}

// ================= DRIP RATE =================
void calculateDripRate() {

  dripRate = (prevWeight - weight) / 2.0;

  if (dripRate < 0) dripRate = 0;

  Serial.print("DripRate: ");
  Serial.println(dripRate);
}

// ================= FIREBASE READ =================
void readFirebase() {

  Firebase.getString(fbdo, "/ESP001/control/mode");
  mode = fbdo.stringData();

  Firebase.getFloat(fbdo, "/ESP001/settings/minFlow");
  minFlow = fbdo.floatData();

  Firebase.getFloat(fbdo, "/ESP001/settings/maxFlow");
  maxFlow = fbdo.floatData();
}

// ================= CONTROL =================
void controlValve() {

  // 🔴 MANUAL MODES
  if (mode == "OPEN") {
    valve.write(180);
  }

  else if (mode == "CLOSE") {
    valve.write(0);
  }

  // 🟢 AUTO MODE
  else if (mode == "AUTO") {

    if (dripRate < minFlow) {
      valve.write(180);
    }

    else if (dripRate > maxFlow) {
      valve.write(0);
    }

    else {
      valve.write(90);
    }
  }
}

// ================= ALERT =================
void checkAlerts() {

  if (!fluidPresent) {
    triggerBuzzer();
    sendAlert("NO_FLUID", "HIGH", "No fluid detected");
  }

  if (weight < 20) {
    triggerBuzzer();
    sendAlert("CRITICAL_LOW", "HIGH", "Replace immediately");
  }

  else if (weight < 50) {
    sendAlert("LOW_FLUID", "MEDIUM", "Prepare replacement");
  }

  // 🔥 Temperature Safety
  if (temperature > 30) {
    triggerBuzzer();
    sendAlert("HIGH_TEMP", "WARNING", "Fluid too hot");
  }

  if (temperature < 15) {
    sendAlert("LOW_TEMP", "WARNING", "Fluid too cold");
  }
}

// ================= BUZZER =================
void triggerBuzzer() {
  digitalWrite(BUZZER_PIN, HIGH);
  delay(200);
  digitalWrite(BUZZER_PIN, LOW);
}

// ================= ALERT PUSH =================
void sendAlert(String type, String severity, String msg) {

  String path = "/ESP001/alerts";

  FirebaseJson json;
  json.set("timestamp", millis());
  json.set("type", type);
  json.set("severity", severity);
  json.set("message", msg);

  Firebase.push(fbdo, path, json);
}

// ================= SEND DATA =================
void sendData() {

  Firebase.setFloat(fbdo, "/ESP001/data/weight", weight);
  Firebase.setFloat(fbdo, "/ESP001/data/dripRate", dripRate);
  Firebase.setFloat(fbdo, "/ESP001/data/temp", temperature);
  Firebase.setBool(fbdo, "/ESP001/data/fluidPresent", fluidPresent);

  int pos = valve.read();

  String state;
  if (pos == 180) state = "OPEN";
  else if (pos == 0) state = "CLOSE";
  else state = "HOLD";

  Firebase.setString(fbdo, "/ESP001/data/valveState", state);
}
