/*
 * Note:  The SPI pins can be manually configured by using `SPI.begin(sck, miso, mosi, cs).`
 *        Alternatively, you can change the CS pin and use the other default settings by using `SD.begin(cs)`.
 *
 * +--------------+---------+-------+----------+----------+----------+----------+----------+
 * | SPI Pin Name | ESP8266 | ESP32 | ESP32‑S2 | ESP32‑S3 | ESP32‑C3 | ESP32‑C6 | ESP32‑H2 |
 * +==============+=========+=======+==========+==========+==========+==========+==========+
 * | CS (SS)      | GPIO15  | GPIO5 | GPIO34   | GPIO10   | GPIO7    | GPIO18   | GPIO0    |
 * +--------------+---------+-------+----------+----------+----------+----------+----------+
 * | DI (MOSI)    | GPIO13  | GPIO23| GPIO35   | GPIO11   | GPIO6    | GPIO19   | GPIO25   |
 * +--------------+---------+-------+----------+----------+----------+----------+----------+
 * | DO (MISO)    | GPIO12  | GPIO19| GPIO37   | GPIO13   | GPIO5    | GPIO20   | GPIO11   |
 * +--------------+---------+-------+----------+----------+----------+----------+----------+
 * | SCK (SCLK)   | GPIO14  | GPIO18| GPIO36   | GPIO12   | GPIO4    | GPIO21   | GPIO10   |
 * +--------------+---------+-------+----------+----------+----------+----------+----------+
 *
 * For more info see file README.md in this library or on URL:
 * https://github.com/espressif/arduino-esp32/tree/master/libraries/SD
 */

#include <BluetoothSerial.h>

#include <FS.h>
#include <SD.h>
#include <SPI.h>

#include <Wire.h>
#include <Adafruit_GFX.h>
#include <Adafruit_SSD1306.h>

#define SCREEN_WIDTH 128 // OLED display width, in pixels
#define SCREEN_HEIGHT 64 // OLED display height, in pixels

// Declaration for an SSD1306 display connected to I2C (SDA, SCL pins)
#define OLED_RESET     -1 // Reset pin # (or -1 if sharing Arduino reset pin)
Adafruit_SSD1306 display(SCREEN_WIDTH, SCREEN_HEIGHT, &Wire, OLED_RESET);

/* 
 * +------------------------------------------------------------------+
 * |    BMP header – packed to avoid compiler padding (important!)    |
 * +------------------------------------------------------------------+ 
 */
#pragma pack(push,1)
struct BMPHeader {
  uint16_t bfType;       // 0x4D42 = "BM"
  uint32_t bfSize;
  uint16_t bfReserved1;
  uint16_t bfReserved2;
  uint32_t bfOffBits;    // offset to start of pixel data
  uint32_t biSize;       // header size (must be 40)
  int32_t  biWidth;
  int32_t  biHeight;    // negative = top‑down, positive = bottom‑up
  uint16_t biPlanes;
  uint16_t biBitCount;   // must be 1 for monochrome
  uint32_t biCompression;// 0 = BI_RGB (no compression)
  uint32_t biSizeImage;  // may be 0 for BI_RGB
  int32_t  biXPelsPerMeter;
  int32_t  biYPelsPerMeter;
  uint32_t biClrUsed;
  uint32_t biClrImportant;
};
#pragma pack(pop)


/* 
 * +------------------------------------------------------------------+
 * |                 File system I/O functions                        |
 * +------------------------------------------------------------------+ 
 */

void listDir(fs::FS &fs, const char * dirname, uint8_t levels){
  Serial.printf("Listing directory: %s\n", dirname);

  File root = fs.open(dirname);
  if(!root){
    Serial.println("Failed to open directory");
    return;
  }
  if(!root.isDirectory()){
    Serial.println("Not a directory");
    return;
  }

  File file = root.openNextFile();
  while(file){
    if(file.isDirectory()){
      Serial.print("  DIR : ");
      Serial.println(file.name());
      if(levels){
        listDir(fs, file.name(), levels -1);
      }
    } else {
      Serial.print("  FILE: ");
      Serial.print(file.name());
      Serial.print("  SIZE: ");
      Serial.println(file.size());
    }
    file = root.openNextFile();
  }
}

void createDir(fs::FS &fs, const char * path){
  Serial.printf("Creating Dir: %s\n", path);
  if(fs.mkdir(path)){
    Serial.println("Dir created");
  } else {
    Serial.println("mkdir failed");
  }
}

void removeDir(fs::FS &fs, const char * path){
  Serial.printf("Removing Dir: %s\n", path);
  if(fs.rmdir(path)){
    Serial.println("Dir removed");
  } else {
    Serial.println("rmdir failed");
  }
}

String readFile(fs::FS &fs, const char * path){
  Serial.printf("Reading file: %s\n", path);

  File file = fs.open(path);
  if (!file) {
		return "Failed to open file for reading";
  }

	String s;
	while (file.available())
	{
		char charRead = file.read();
		s += charRead;
	}
	return s;
}

void writeFile(fs::FS &fs, const char * path, const char * message) {
  Serial.printf("Writing file: %s\n", path);

  File file = fs.open(path, FILE_WRITE);
  if(!file){
    Serial.println("Failed to open file for writing");
    return;
  }
  if(file.print(message)){
    Serial.println("File written");
  } else {
    Serial.println("Write failed");
  }
  file.close();
}

void appendFile(fs::FS &fs, const char * path, const char * message) {
  Serial.printf("Appending to file: %s\n", path);

  File file = fs.open(path, FILE_APPEND);
  if(!file){
    Serial.println("Failed to open file for appending");
    return;
  }
  if(file.print(message)){
      Serial.println("Message appended");
  } else {
    Serial.println("Append failed");
  }
  file.close();
}

void renameFile(fs::FS &fs, const char * path1, const char * path2) {
  Serial.printf("Renaming file %s to %s\n", path1, path2);
  if (fs.rename(path1, path2)) {
    Serial.println("File renamed");
  } else {
    Serial.println("Rename failed");
  }
}

void deleteFile(fs::FS &fs, const char * path) {
  Serial.printf("Deleting file: %s\n", path);
  if(fs.remove(path)){
    Serial.println("File deleted");
  } else {
    Serial.println("Delete failed");
  }
}

void testFileIO(fs::FS &fs, const char * path) {
  File file = fs.open(path);
  static uint8_t buf[512];
  size_t len = 0;
  uint32_t start = millis();
  uint32_t end = start;
  if(file){
    len = file.size();
    size_t flen = len;
    start = millis();
    while(len){
      size_t toRead = len;
      if(toRead > 512){
        toRead = 512;
      }
      file.read(buf, toRead);
      len -= toRead;
    }
    end = millis() - start;
    Serial.printf("%u bytes read for %u ms\n", flen, end);
    file.close();
  } else {
    Serial.println("Failed to open file for reading");
  }


  file = fs.open(path, FILE_WRITE);
  if(!file){
    Serial.println("Failed to open file for writing");
    return;
  }

  size_t i;
  start = millis();
  for(i=0; i<2048; i++){
    file.write(buf, 512);
  }
  end = millis() - start;
  Serial.printf("%u bytes written for %u ms\n", 2048 * 512, end);
  file.close();
}

/* 
 * +------------------------------------------------------------------+
 * |                       Parsing helpers                            |
 * +------------------------------------------------------------------+ 
 */

std::vector<String> splitCsv(const String &src) {
    std::vector<String> result;          // the list we will return
    int startIdx = 0;                    // start index of the next token

    // Walk through the whole source string
    while (startIdx < src.length())
    {
        // Find the next comma (or end‑of‑string)
        int commaIdx = src.indexOf(',', startIdx);
        if (commaIdx == -1)               // no more commas → last token
            commaIdx = src.length();

        // Extract the substring that lies between startIdx and commaIdx
        String token = src.substring(startIdx, commaIdx);

        // Trim leading / trailing whitespace (optional but handy)
        token.trim();

        // Push the cleaned token into the vector (ignore empty tokens if you wish)
        if (token.length() > 0)           // <-- comment this line to keep empties
            result.push_back(token);

        // Move startIdx past the comma we just processed
        startIdx = commaIdx + 1;
    }
    return result;
}

/* 
 * +------------------------------------------------------------------+
 * |                      Display functions                           |
 * +------------------------------------------------------------------+ 
 */

static void displayDebugSequence() {
  // Show initial display buffer contents on the screen --
  // the library initializes this with an Adafruit splash screen.
  display.display();
  delay(2000); // Pause for 2 seconds

  // Clear the buffer
  display.clearDisplay();

  // Draw a single pixel in white
  display.drawPixel(10, 10, WHITE);

  // Show the display buffer on the screen. You MUST call display() after
  // drawing commands to make them visible on screen!
  display.display();
  delay(2000);
}

void playAnimation(const char *folder) {
  String animationFilePath = String(folder) + "/animation.txt";
  String rawAnimationCsv = readFile(SD, animationFilePath.c_str());
  std::vector<String> animation = splitCsv(rawAnimationCsv);
  for (String &frame : animation) {
    Serial.println(frame);
    String framePath =  String(folder) + "/" + frame + ".bmp";
    readAndDisplayFile(framePath.c_str());
    delay(100);
  }
}

void readAndDisplayFile(const char *path) {
  File bmp = SD.open(path, FILE_READ);
  if (!bmp) {
    Serial.println(F("❌ Impossible d'ouvrir le BMP"));
    return;
  }
  Serial.println(F("Fichier BMP ouvert"));

  // ----------- 1. Read header ---------------------------------------
  BMPHeader hdr;
  if (bmp.read((uint8_t *)&hdr, sizeof(BMPHeader)) != sizeof(BMPHeader)) {
    Serial.println(F("⚠️ Header read error"));
    bmp.close(); return;
  }
  dumpHeader(hdr);

  // ----------- 2. Basic validation ---------------------------------
  if (hdr.bfType != 0x4D42) {
    Serial.println(F("⚠️ Not a BMP file"));
    bmp.close(); return;
  }
  if (hdr.biBitCount != 1) {
    Serial.println(F("⚠️ BMP is not 1‑bit"));
    bmp.close(); return;
  }
  if (hdr.biCompression != 0) {
    Serial.println(F("⚠️ BMP is compressed – not supported by this loader"));
    bmp.close(); return;
  }

  // ----------- 3. Size sanity check --------------------------------
  if (hdr.biWidth != SCREEN_WIDTH || abs(hdr.biHeight) != SCREEN_HEIGHT) {
    Serial.printf(F("⚠️ Expected %dx%d, got %ldx%ld – proceeding anyway\n"),
                  SCREEN_WIDTH, SCREEN_HEIGHT,
                  hdr.biWidth, hdr.biHeight);
    // We will still try to draw the overlapping area.
  }

  // ----------- 4. Compute stride (bytes per line) -------------------
  // BMP lines are padded to a 4‑byte boundary.
  int bmpStride = ((hdr.biWidth + 31) / 32) * 4;   // always a multiple of 4
  // Number of bytes that actually belong to the picture (without padding)
  int picStride = (hdr.biWidth + 7) / 8;           // ceil(width/8)

  // ----------- 5. Allocate a clean buffer for drawBitmap() ----------
  // drawBitmap expects a contiguous array of size picStride * height
  uint32_t imgSize = picStride * SCREEN_HEIGHT;
  uint8_t *imgBuf = (uint8_t *)malloc(imgSize);
  if (!imgBuf) {
    Serial.println(F("❌ Unable to allocate RAM for image"));
    bmp.close(); return;
  }
  memset(imgBuf, 0, imgSize);   // initialise à noir

  // ----------- 6. Seek to first pixel byte -------------------------
  bmp.seek(hdr.bfOffBits);

  // ----------- 7. Read each line, strip padding, store top‑down -----
  bool bottomUp = (hdr.biHeight > 0);   // true → rows stored bottom‑up
  for (int y = 0; y < SCREEN_HEIGHT; ++y) {
    // Which line in the BMP file corresponds to the current screen line?
    int srcLine = bottomUp ? (SCREEN_HEIGHT - 1 - y) : y;

    // Move file cursor to the beginning of that source line
    uint32_t linePos = hdr.bfOffBits + (uint32_t)srcLine * bmpStride;
    bmp.seek(linePos);

    // Temporary buffer that holds the whole BMP line (including padding)
    uint8_t lineTmp[bmpStride];
    bmp.read(lineTmp, bmpStride);

    // Copy only the useful part (picStride bytes) into our final buffer
    memcpy(imgBuf + y * picStride, lineTmp, picStride);
  }

  // ----------- 8. Draw with drawBitmap() ---------------------------
  // Colors: WHITE = pixel on, BLACK = pixel off (adjust if your display uses opposite polarity)
  display.clearDisplay();
  display.drawBitmap(0, 0, imgBuf, SCREEN_WIDTH, SCREEN_HEIGHT, SSD1306_WHITE, SSD1306_BLACK);
  display.display();

  // ----------- 9. Cleanup -----------------------------------------
  free(imgBuf);
  bmp.close();
}

/* 
 * +------------------------------------------------------------------+
 * |                       BMP files handlers                         |
 * +------------------------------------------------------------------+ 
 */

static void dumpHeader(const BMPHeader &h) {
  Serial.println(F("\n--- BMP HEADER ------------------------------------------------"));
  Serial.printf("bfType      : 0x%04X (should be 0x4D42)\n", h.bfType);
  Serial.printf("bfSize      : %lu bytes\n",    h.bfSize);
  Serial.printf("bfOffBits   : %lu (pixel data offset)\n", h.bfOffBits);
  Serial.printf("biSize      : %lu (header size, usually 40)\n", h.biSize);
  Serial.printf("biWidth     : %ld px\n", h.biWidth);
  Serial.printf("biHeight    : %ld px (neg → top‑down)\n", h.biHeight);
  Serial.printf("biPlanes    : %u\n", h.biPlanes);
  Serial.printf("biBitCount  : %u (1 = monochrome)\n", h.biBitCount);
  Serial.printf("biCompression: %lu (0 = BI_RGB)\n", h.biCompression);
  Serial.println(F("----------------------------------------------------------------"));
}



/* 
 * +------------------------------------------------------------------+
 * |                       SD cards handlers                          |
 * +------------------------------------------------------------------+ 
 */

static void showSdCardType(const uint8_t cardType) {
  if(cardType == CARD_NONE){
    Serial.println("No SD card attached");
    return;
  }

  Serial.print("SD Card Type: ");
  if(cardType == CARD_MMC){
    Serial.println("MMC");
  } else if(cardType == CARD_SD){
    Serial.println("SDSC");
  } else if(cardType == CARD_SDHC){
    Serial.println("SDHC");
  } else {
    Serial.println("UNKNOWN");
  }
}

static void showSdCardSize(const uint64_t rawSdCardSize) {
  uint64_t cardSize = rawSdCardSize / (1024 * 1024);
  Serial.printf("SD Card Size: %lluMB\n", cardSize);
}

void setup(){
  Serial.begin(115200);
  if(!SD.begin(5)){
    Serial.println("Card Mount Failed");
    return;
  }
  
  showSdCardType(SD.cardType());

  showSdCardSize(SD.cardSize());


  // SSD1306_SWITCHCAPVCC = generate display voltage from 3.3V internally
  if(!display.begin(SSD1306_SWITCHCAPVCC, 0x3C)) { 
    Serial.println(F("SSD1306 allocation failed"));
    for(;;); // Don't proceed, loop forever
  }

  displayDebugSequence();

}

void loop() {

  readAndDisplayFile("/faces/neutral.bmp");

  playAnimation("/faces");

  delay(5*60*1000);
}
