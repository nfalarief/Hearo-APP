import { prisma } from "./prisma";
import bcrypt from "bcryptjs";

async function main() {
  console.log("🌱 Memulai seeding database Hearo AI sesuai Alur Aktivitas...");

  // 0. Seed Akun Demo untuk Pengujian Login
  const demoPasswordHash = await bcrypt.hash("password123", 10);
  await prisma.user.upsert({
    where: { username: "hearo" },
    create: {
      email: "hearo@hearo.ai",
      username: "hearo",
      passwordHash: demoPasswordHash,
      fullName: "Hearo Demo User",
      role: "USER",
      profile: {
        create: {
          hearingStatus: "DEAF",
          bio: "Akun Demo Hearo AI",
        },
      },
    },
    update: {},
  });
  console.log("✅ Akun demo (hearo / password123) siap.");

  // 1. Seed Learning Levels (Beginner, Intermediate, Advanced)
  const beginnerLevel = await prisma.learningLevel.upsert({
    where: { code: "beginner" },
    create: {
      code: "beginner",
      title: "Beginner",
      description: "Pilihan materi Alfabet A–Z dan Angka 1–10 dalam Bahasa Isyarat Indonesia (BISINDO).",
      orderIndex: 1,
    },
    update: {
      title: "Beginner",
      description: "Pilihan materi Alfabet A–Z dan Angka 1–10 dalam Bahasa Isyarat Indonesia (BISINDO).",
    },
  });

  const intermediateLevel = await prisma.learningLevel.upsert({
    where: { code: "intermediate" },
    create: {
      code: "intermediate",
      title: "Intermediate",
      description: "Tebak arti gerakan isyarat melalui animasi interaktif untuk menguji pemahaman kosakata.",
      orderIndex: 2,
    },
    update: {
      title: "Intermediate",
      description: "Tebak arti gerakan isyarat melalui animasi interaktif untuk menguji pemahaman kosakata.",
    },
  });

  const advancedLevel = await prisma.learningLevel.upsert({
    where: { code: "advanced" },
    create: {
      code: "advanced",
      title: "Advanced",
      description: "Susun kalimat bahasa isyarat dengan struktur S-P-O (Subjek, Predikat, Objek).",
      orderIndex: 3,
    },
    update: {
      title: "Advanced",
      description: "Susun kalimat bahasa isyarat dengan struktur S-P-O (Subjek, Predikat, Objek).",
    },
  });

  console.log("✅ Learning Levels (Beginner, Intermediate, Advanced) siap.");

  // ==========================================
  // A. LEVEL BEGINNER: Alfabet & Angka
  // ==========================================
  let abjadCategory = await prisma.learningCategory.findFirst({
    where: { levelId: beginnerLevel.id, name: "Alfabet A–Z" },
  });
  if (!abjadCategory) {
    abjadCategory = await prisma.learningCategory.create({
      data: {
        levelId: beginnerLevel.id,
        name: "Alfabet A–Z",
        iconUrl: "assets/images/abjat.png",
        orderIndex: 1,
      },
    });
  }

  let angkaCategory = await prisma.learningCategory.findFirst({
    where: { levelId: beginnerLevel.id, name: "Angka 1–10" },
  });
  if (!angkaCategory) {
    angkaCategory = await prisma.learningCategory.create({
      data: {
        levelId: beginnerLevel.id,
        name: "Angka 1–10",
        iconUrl: "assets/images/angka.png",
        orderIndex: 2,
      },
    });
  }

  // Materi Alfabet (A - Z)
  const alphabetList = [
    { char: "A", howTo: "Kepalkan tangan kanan dengan posisi ibu jari berada tegak lurus di samping jari telunjuk.", pos: "Posisi tangan menghadap ke depan.", tips: "Jangan masukkan ibu jari ke dalam kepalan agar tidak tertukar dengan huruf S." },
    { char: "B", howTo: "Buka telapak tangan dengan keempat jari rapat mengarah ke atas lalu tekuk ibu jari ke depan telapak tangan.", pos: "Telapak tangan menghadap ke depan.", tips: "Pastikan jari-jari sangat rapat agar terlihat seperti dinding datar." },
    { char: "C", howTo: "Lengkungkan keempat jari dan ibu jari hingga membentuk lengkungan setengah lingkaran.", pos: "Tangan menyamping sehingga bentuk C terlihat jelas.", tips: "Bayangkan kamu sedang memegang gelas besar." },
    { char: "D", howTo: "Angkat jari telunjuk lurus ke atas sementara ujung ibu jari bertemu dengan ujung jari tengah, manis, dan kelingking.", pos: "Telapak tangan menghadap ke depan/samping sedikit.", tips: "Pastikan hanya telunjuk yang berdiri tegak." },
    { char: "E", howTo: "Tekuk semua jari ke arah dalam telapak tangan dengan ujung kuku menyentuh sisi ibu jari.", pos: "Telapak menghadap ke depan.", tips: "Bentuknya mirip cakar yang menguncup rapat." },
    { char: "F", howTo: "Pertemukan ujung jari telunjuk dan ibu jari hingga membentuk lingkaran (seperti tanda OK). Tiga jari lainnya dibuka tegak ke atas.", pos: "Telapak tangan menghadap ke depan.", tips: "Pastikan 3 jari lainnya lurus tegak." },
    { char: "G", howTo: "Posisikan jari telunjuk dan ibu jari sejajar menunjuk ke samping secara horizontal.", pos: "Telapak tangan menghadap ke arah tubuh (menyamping).", tips: "Jarak antara telunjuk dan ibu jari jangan terlalu lebar." },
    { char: "H", howTo: "Posisikan jari telunjuk dan jari tengah lurus ke samping secara horizontal, rapat bersama.", pos: "Telapak tangan menghadap ke arah tubuh.", tips: "Sama seperti G namun memakai dua jari." },
    { char: "I", howTo: "Kepalkan tangan dan angkat hanya jari kelingking tegak lurus ke atas.", pos: "Telapak tangan menghadap ke depan.", tips: "Ibu jari mengunci jari telunjuk, tengah, dan manis." },
    { char: "J", howTo: "Mulai dari posisi huruf I (kelingking tegak), lalu gerakkan kelingking membentuk lengkungan huruf J di udara.", pos: "Menghadap ke depan lalu meliuk.", tips: "Gerakan pergelangan tangan harus luwes." },
  ];

  for (let i = 0; i < alphabetList.length; i++) {
    const item = alphabetList[i];
    await prisma.lesson.upsert({
      where: { id: `lesson-alphabet-${item.char}` },
      create: {
        id: `lesson-alphabet-${item.char}`,
        categoryId: abjadCategory.id,
        lessonType: "STUDY",
        title: `Huruf ${item.char}`,
        characterCode: item.char,
        imageUrl: `assets/images/${item.char.toLowerCase()}.png`,
        animationUrl: `assets/animations/${item.char.toLowerCase()}.gif`,
        howToSign: item.howTo,
        handPosition: item.pos,
        tips: item.tips,
        usageExample: `Digunakan saat mengeja kata dengan huruf ${item.char}.`,
        orderIndex: i + 1,
      },
      update: {
        lessonType: "STUDY",
        howToSign: item.howTo,
        handPosition: item.pos,
        tips: item.tips,
      },
    });
  }

  // Materi Angka (1 - 10)
  for (let num = 1; num <= 10; num++) {
    await prisma.lesson.upsert({
      where: { id: `lesson-number-${num}` },
      create: {
        id: `lesson-number-${num}`,
        categoryId: angkaCategory.id,
        lessonType: "STUDY",
        title: `Angka ${num}`,
        characterCode: String(num),
        imageUrl: `assets/images/${num}.png`,
        animationUrl: `assets/animations/${num}.gif`,
        howToSign: `Bentuk isyarat angka ${num} sesuai kaidah BISINDO di depan dada.`,
        handPosition: "Telapak tangan menghadap ke depan lawan bicara.",
        tips: "Posisikan jari dengan stabil tanpa tergesa-gesa.",
        usageExample: `Digunakan untuk menyebutkan bilangan atau kuantitas ${num}.`,
        orderIndex: num,
      },
      update: {
        lessonType: "STUDY",
      },
    });
  }

  console.log("✅ Beginner (Alfabet A–Z & Angka 1–10) siap.");

  // ==========================================
  // B. LEVEL INTERMEDIATE: Tebak Gerakan Isyarat
  // ==========================================
  let intermediateCategory = await prisma.learningCategory.findFirst({
    where: { levelId: intermediateLevel.id, name: "Tebak Isyarat Kosakata" },
  });
  if (!intermediateCategory) {
    intermediateCategory = await prisma.learningCategory.create({
      data: {
        levelId: intermediateLevel.id,
        name: "Tebak Isyarat Kosakata",
        iconUrl: "assets/images/intermediate.png",
        orderIndex: 1,
      },
    });
  }

  const intermediateQuizzes = [
    {
      id: "quiz-intermediate-1",
      title: "Kuis Kosakata: Sapaan Sopan",
      animationUrl: "assets/animations/terimakasih.gif",
      questionText: "Amati animasi gerakan isyarat berikut. Apakah arti dari gerakan tersebut?",
      options: ["Terima Kasih", "Sama-sama", "Maaf", "Tolong"],
      correctAnswer: "Terima Kasih",
      explanation: "Gerakan meletakkan ujung jari di dagu lalu diarahkan ke depan melambangkan ucapan terima kasih yang tulus dalam BISINDO.",
      orderIndex: 1,
    },
    {
      id: "quiz-intermediate-2",
      title: "Kuis Kosakata: Permohonan Maaf",
      animationUrl: "assets/animations/maaf.gif",
      questionText: "Amati animasi gerakan isyarat berikut. Apakah arti dari gerakan tersebut?",
      options: ["Permisi", "Maaf", "Halo", "Sampai Jumpa"],
      correctAnswer: "Maaf",
      explanation: "Mengepalkan tangan di depan dada lalu memutar searah jarum jam merupakan isyarat untuk meminta maaf.",
      orderIndex: 2,
    },
    {
      id: "quiz-intermediate-3",
      title: "Kuis Kosakata: Meminta Bantuan",
      animationUrl: "assets/animations/tolong.gif",
      questionText: "Amati animasi gerakan isyarat berikut. Apakah arti dari gerakan tersebut?",
      options: ["Makan", "Minum", "Tolong", "Pergi"],
      correctAnswer: "Tolong",
      explanation: "Satu telapak tangan terbuka yang menopang kepalan tangan lain melambangkan permohonan pertolongan/bantuan.",
      orderIndex: 3,
    },
  ];

  for (const q of intermediateQuizzes) {
    await prisma.lesson.upsert({
      where: { id: q.id },
      create: {
        id: q.id,
        categoryId: intermediateCategory.id,
        lessonType: "QUIZ_WORD",
        title: q.title,
        animationUrl: q.animationUrl,
        questionText: q.questionText,
        options: q.options,
        correctAnswer: q.correctAnswer,
        explanation: q.explanation,
        orderIndex: q.orderIndex,
      },
      update: {
        lessonType: "QUIZ_WORD",
        questionText: q.questionText,
        options: q.options,
        correctAnswer: q.correctAnswer,
        explanation: q.explanation,
      },
    });
  }

  console.log("✅ Intermediate (Tebak Gerakan Isyarat) siap.");

  // ==========================================
  // C. LEVEL ADVANCED: Susun Kalimat S-P-O
  // ==========================================
  let advancedCategory = await prisma.learningCategory.findFirst({
    where: { levelId: advancedLevel.id, name: "Struktur Kalimat S-P-O" },
  });
  if (!advancedCategory) {
    advancedCategory = await prisma.learningCategory.create({
      data: {
        levelId: advancedLevel.id,
        name: "Struktur Kalimat S-P-O",
        iconUrl: "assets/images/advanced.png",
        orderIndex: 1,
      },
    });
  }

  const advancedQuizzes = [
    {
      id: "quiz-advanced-1",
      title: "Kalimat S-P-O 1: Aktivitas Sehari-hari",
      animationUrl: "assets/animations/spo_saya_makan_nasi.gif",
      questionText: "Amati rangkaian gerakan animasi isyarat berikut. Susunlah kata-kata yang tersedia menjadi kalimat berstruktur Subjek - Predikat - Objek (S-P-O) yang benar!",
      spoSubject: "Saya",
      spoPredicate: "Makan",
      spoObject: "Nasi",
      scrambledWords: ["Nasi", "Saya", "Makan"],
      correctAnswer: "Saya Makan Nasi",
      explanation: "Subjek: 'Saya' (menunjuk dada), Predikat: 'Makan' (gerakan ujung jari mengarah ke mulut), Objek: 'Nasi' (isyarat bulir makanan/nasi).",
      orderIndex: 1,
    },
    {
      id: "quiz-advanced-2",
      title: "Kalimat S-P-O 2: Kegiatan Belajar",
      animationUrl: "assets/animations/spo_ibu_membaca_buku.gif",
      questionText: "Amati rangkaian gerakan animasi isyarat berikut. Susunlah kata-kata yang tersedia menjadi kalimat berstruktur Subjek - Predikat - Objek (S-P-O) yang benar!",
      spoSubject: "Ibu",
      spoPredicate: "Membaca",
      spoObject: "Buku",
      scrambledWords: ["Buku", "Ibu", "Membaca"],
      correctAnswer: "Ibu Membaca Buku",
      explanation: "Subjek: 'Ibu' (isyarat perempuan/ibu), Predikat: 'Membaca' (dua jari mengamati telapak tangan), Objek: 'Buku' (kedua telapak membuka seperti lembaran buku).",
      orderIndex: 2,
    },
    {
      id: "quiz-advanced-3",
      title: "Kalimat S-P-O 3: Kebiasaan Pagi",
      animationUrl: "assets/animations/spo_ayah_minum_kopi.gif",
      questionText: "Amati rangkaian gerakan animasi isyarat berikut. Susunlah kata-kata yang tersedia menjadi kalimat berstruktur Subjek - Predikat - Objek (S-P-O) yang benar!",
      spoSubject: "Ayah",
      spoPredicate: "Minum",
      spoObject: "Kopi",
      scrambledWords: ["Kopi", "Ayah", "Minum"],
      correctAnswer: "Ayah Minum Kopi",
      explanation: "Subjek: 'Ayah' (isyarat kumis/ayah), Predikat: 'Minum' (isyarat cangkir ke bibir), Objek: 'Kopi' (isyarat mengaduk cangkir kecil).",
      orderIndex: 3,
    },
  ];

  for (const q of advancedQuizzes) {
    await prisma.lesson.upsert({
      where: { id: q.id },
      create: {
        id: q.id,
        categoryId: advancedCategory.id,
        lessonType: "QUIZ_SPO",
        title: q.title,
        animationUrl: q.animationUrl,
        questionText: q.questionText,
        spoSubject: q.spoSubject,
        spoPredicate: q.spoPredicate,
        spoObject: q.spoObject,
        scrambledWords: q.scrambledWords,
        correctAnswer: q.correctAnswer,
        explanation: q.explanation,
        orderIndex: q.orderIndex,
      },
      update: {
        lessonType: "QUIZ_SPO",
        questionText: q.questionText,
        spoSubject: q.spoSubject,
        spoPredicate: q.spoPredicate,
        spoObject: q.spoObject,
        scrambledWords: q.scrambledWords,
        correctAnswer: q.correctAnswer,
        explanation: q.explanation,
      },
    });
  }

  console.log("✅ Advanced (Susun Kalimat S-P-O) siap.");

  // ==========================================
  // D. SEED GAMES & DEFAULT QUICK PHRASES
  // ==========================================
  await prisma.game.upsert({
    where: { code: "mirror_practice" },
    create: {
      code: "mirror_practice",
      name: "Mirror Practice",
      description: "Latihan menirukan gerakan isyarat dengan kamera langsung secara real-time.",
      bannerUrl: "assets/images/miror.png",
    },
    update: {},
  });

  await prisma.game.upsert({
    where: { code: "memory_practice" },
    create: {
      code: "memory_practice",
      name: "Memory Practice",
      description: "Tebak makna isyarat untuk melatih daya ingat komunikasi isyarat.",
      bannerUrl: "assets/images/memory.png",
    },
    update: {},
  });

  const defaultPhrases = ["Terimakasih", "Sama-sama", "Ok", "Sampai nanti", "Saya", "Kamu"];
  for (let i = 0; i < defaultPhrases.length; i++) {
    const phrase = defaultPhrases[i];
    const existing = await prisma.quickPhrase.findFirst({
      where: { userId: null, phraseText: phrase },
    });
    if (!existing) {
      await prisma.quickPhrase.create({
        data: {
          userId: null,
          phraseText: phrase,
          orderIndex: i + 1,
        },
      });
    }
  }

  console.log("🎉 Seeding database Hearo AI selesai dengan sempurna untuk semua level!");
}

main()
  .catch((e) => {
    console.error("❌ Seeding Error:", e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
