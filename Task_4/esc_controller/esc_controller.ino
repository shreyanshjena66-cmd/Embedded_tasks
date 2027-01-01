/*
 * Task 4 - Option A: Variable-Speed Actuator (ESC Design)
 * Controls a DC motor via MOSFET PWM from a potentiometer input.
 * Features:
 *   - 0 to 100% continuous duty cycle control
 *   - Non-blocking soft start / soft stop ramping
 *   - Serial Monitor telemetry of target & actual duty cycle
 */

const int POT_PIN   = A0;  // Potentiometer wiper connected to A0
const int PWM_PIN   = 9;   // Timer1 PWM output driving MOSFET gate

// Ramping parameters (controls soft start / soft stop speed)
const unsigned long RAMP_INTERVAL_MS   = 20;   // Update PWM every 20 ms
const int           RAMP_STEP          = 2;    // Change by ~2 PWM counts per step (~2.5s for 0->100%)

// Serial reporting interval
const unsigned long SERIAL_INTERVAL_MS = 250;  // Print status every 250 ms

int currentPWM = 0;       // Current actual PWM value (0 - 255)
int targetPWM  = 0;       // Desired PWM value from potentiometer (0 - 255)

unsigned long lastRampTime   = 0;
unsigned long lastSerialTime = 0;

void setup() {
  pinMode(PWM_PIN, OUTPUT);
  analogWrite(PWM_PIN, 0);          // Ensure motor starts stopped

  Serial.begin(9600);
  Serial.println("=== ESC Variable-Speed Actuator Initialized ===");
  Serial.println("Target (%) | Actual (%) | PWM (0-255)");
  Serial.println("------------------------------------------");
}

void loop() {
  unsigned long now = millis();

  // 1. Read potentiometer and map 0-1023 -> 0-255 PWM
  int potValue = analogRead(POT_PIN);
  targetPWM = map(potValue, 0, 1023, 0, 255);

  // Deadband at the very bottom so motor cleanly turns off
  if (potValue < 15) {
    targetPWM = 0;
  }

  // 2. Soft start / soft stop: ramp currentPWM toward targetPWM
  if (now - lastRampTime >= RAMP_INTERVAL_MS) {
    lastRampTime = now;

    if (currentPWM < targetPWM) {
      currentPWM += RAMP_STEP;
      if (currentPWM > targetPWM) currentPWM = targetPWM;
    } else if (currentPWM > targetPWM) {
      currentPWM -= RAMP_STEP;
      if (currentPWM < targetPWM) currentPWM = targetPWM;
    }

    analogWrite(PWM_PIN, currentPWM);
  }

  // 3. Print duty cycle telemetry over Serial
  if (now - lastSerialTime >= SERIAL_INTERVAL_MS) {
    lastSerialTime = now;

    int targetPct = map(targetPWM, 0, 255, 0, 100);
    int actualPct = map(currentPWM, 0, 255, 0, 100);

    Serial.print("    ");
    Serial.print(targetPct);
    Serial.print("%     |     ");
    Serial.print(actualPct);
    Serial.print("%     |     ");
    Serial.println(currentPWM);
  }
}