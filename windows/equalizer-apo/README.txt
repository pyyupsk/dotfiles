ตั้ง EQ ของ Truthear Gate บน Windows 11
=========================================

ไฟล์ในโฟลเดอร์นี้ (D:\Gate-EQ)
  Gate-0-Stock.txt   ไม่มี EQ (เสียงเดิมของหูฟัง)
  Gate-1-AutoEq.txt  ค่าจาก autoeq.app
  Gate-2-Mix.txt     อุ่น + เพิ่มแหลมนิดหน่อย
  Gate-3-Warm.txt    เบสอุ่น 5 band
  Gate-4-Valorant.txt  สำหรับ Valorant (ฟังทิศทางและระยะ)
  Gate-5-Tilt.txt    ตาม target JM-1 DF -1 dB/oct (timmyv.squig.link) เบสน้อย กลางเด่น
  Gate-6-Deep.txt    ฐาน Tilt + sub-bass 808 กระหึ่ม กลองแน่น กลางอุ่น ลด "ส" โปร่ง (ตัวหลัก, config.txt ชี้ตัวนี้)
  config.txt         ไฟล์สำหรับวางทับ config ของ Equalizer APO

ค่าเหมือนบน Linux ทุกตัว (แปลงจาก preset EasyEffects)
ต่างกันแค่ Windows ไม่มี limiter แต่ preamp ติดลบไว้แล้ว เสียงจึงไม่แตก


1. ติดตั้ง Equalizer APO
   - โหลดจาก https://sourceforge.net/projects/equalizerapo/
   - ติดตั้งตามปกติ ตอนจบจะเปิดหน้าต่าง Configurator ขึ้นมาเอง
   - แท็บ Playback devices: ติ๊กเฉพาะช่องเสียบหูฟังที่ใช้กับ Gate
     (ชื่อประมาณ "Realtek ... Headphones" หรือ "Speakers (Realtek)")
     ห้ามติ๊กจอ HDMI
   - กด OK แล้ว restart เครื่อง 1 ครั้ง

2. ใส่ preset
   - เปิด C:\Program Files\EqualizerAPO\config\
   - เอา config.txt จากโฟลเดอร์นี้ไปวางทับ config.txt ในนั้น
     (ถ้า Windows ถามสิทธิ์ admin ให้กด Continue)
   - มีผลทันที ไม่ต้อง restart

3. เปลี่ยน preset
   - เปิด C:\Program Files\EqualizerAPO\config\config.txt ด้วย Notepad
   - เปลี่ยนเลขชื่อไฟล์ในบรรทัด Include เช่น
       Include: D:\Gate-EQ\Gate-0-Stock.txt
   - Save แล้วเสียงเปลี่ยนทันที
   - หรือใช้ C:\Program Files\EqualizerAPO\Editor.exe ก็ได้
     (มีปุ่มเปิด/ปิด EQ ทั้งหมดให้ฟังเทียบ)

4. ตั้ง Windows (Settings > System > Sound > กดชื่ออุปกรณ์หูฟัง)
   - Audio enhancements: Off
   - Spatial sound: Off (ไม่ใช้ Windows Sonic / Dolby Atmos)
   - Format: 24 bit, 48000 Hz
   - ถ้ามีแอป Realtek Audio Console ให้ปิด effect ทุกตัวในนั้นด้วย

5. Valorant (Settings > Audio)
   - Speaker Configuration: Stereo
   - HRTF: On
   - Spatial sound ของ Windows ต้อง Off (ถ้าเปิดซ้อนกับ HRTF ทิศทางจะเพี้ยน)
   - Loudness Equalization / Audio enhancements ต้อง Off
     (มันดันเสียงเบาให้ดัง เสียงเท้าไกลกับใกล้จึงดังเท่ากัน)
   - ใช้ Gate-4-Valorant.txt (ใช้ได้ทั้งเสียงเกมและเสียงเพื่อนคุย):
       เบส 105 Hz -2 dB   ลดเสียงระเบิด/สกิลที่กลบเสียงเท้า
       2.5 kHz +2 dB      เสียงเท้า เสียงรีโหลด และเสียงพูดชัดขึ้น
       9 kHz +3 dB        เติมร่องของ Gate ช่วง 10 kHz ที่ HRTF ใช้บอก
                          หน้า/หลัง/สูง/ต่ำ
       12 kHz ขึ้นไป -1 dB ลดเสียงสกิลที่แสบหู
     ถ้าแหลมแสบหู ลด 9 kHz เหลือ +1.5 dB
   - ถ้ายังไม่ชัด ลอง Gate-0-Stock.txt (ไม่มี EQ เลย)
   - ลดเสียงลงจนเสียงปืนไม่บาดหู ดังเกินไปจะแยกใกล้ไกลยาก

6. เมื่อ Fosi D2 มาถึง
   - เปิด C:\Program Files\EqualizerAPO\Configurator.exe
   - ติ๊ก Fosi D2 เพิ่ม (ชื่ออาจเป็น "Speakers (Fosi Audio D2)" หรือ USB Audio)
   - restart เครื่อง 1 ครั้ง preset เดิมใช้ได้เลย

ถ้าเสียงไม่เปลี่ยน
   - เปิด Configurator.exe ดูว่าติ๊กอุปกรณ์ถูกตัวหรือยัง
   - เปิด Editor.exe ดูว่ามีข้อความ error สีแดงไหม
   - ถ้า D: ไม่ใช่ไดรฟ์ Shared ให้แก้ D: ใน config.txt เป็นตัวอักษรที่ถูก
