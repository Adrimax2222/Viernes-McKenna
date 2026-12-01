// ============================================================================
// Retratos 2D (busto) estilo cómic semirrealista, generados en SVG.
// Basados en "Referencias Protas" (fotos e ilustraciones del equipo).
// 4 expresiones: neutral, contento, sorprendido, preocupado.
// Si el equipo sube PNG propios a game/assets/portraits, esos tienen prioridad.
// ============================================================================
const Portraits = (() => {
  const INK = "#22140f";
  const C = {
    adri: {
      skin: "#e7b892", sh: "#c48a66", sh2: "#a86c4e", hl: "#f6d6b8",
      hair: "#1e1714", hairMid: "#2e2420", hairHi: "#5b4a40", eye: "#3b2414", brow: "#1b1310",
      jaw: 1.06, cheek: 1.04, glasses: "black", beard: "full",
    },
    victor: {
      skin: "#f0c9ab", sh: "#d39e7d", sh2: "#b77e60", hl: "#fbe3cf",
      hair: "#a9854d", hairMid: "#c6a466", hairHi: "#e8cf95", eye: "#5a3d22", brow: "#7d6036",
      jaw: 0.97, cheek: 0.98, glasses: "clear", beard: "stubble",
    },
    aleix: {
      skin: "#dca883", sh: "#b98260", sh2: "#9b6646", hl: "#f0caa8",
      hair: "#2a1b14", hairMid: "#3e2a1e", hairHi: "#6d4a33", eye: "#3a2414", brow: "#22150f",
      jaw: 0.94, cheek: 0.96, glasses: "black", beard: "goatee", nose: 1.25,
    },
    gabriel: {
      skin: "#f2cfb3", sh: "#d8a888", sh2: "#bf8b6b", hl: "#fde8d6",
      hair: "#a8874f", hairMid: "#c9a96a", hairHi: "#ecd69e", eye: "#4f8a4a", brow: "#8f7040",
      jaw: 0.95, cheek: 0.97, glasses: "round", beard: "none",
    },
  };

  let uid = 0;
  const P = (d, fill, sw = 4, extra = "") => `<path d="${d}" fill="${fill}" stroke="${INK}" stroke-width="${sw}" stroke-linejoin="round" stroke-linecap="round" ${extra}/>`;
  const F = (d, fill, extra = "") => `<path d="${d}" fill="${fill}" ${extra}/>`;
  const L = (d, sw = 3, col = INK, extra = "") => `<path d="${d}" fill="none" stroke="${col}" stroke-width="${sw}" stroke-linecap="round" stroke-linejoin="round" ${extra}/>`;

  // Aleatorio reproducible (para mechones y vello)
  function rng(seed) { let h = seed | 0; return () => { h = Math.imul(h ^ (h >>> 15), 2246822507); h = Math.imul(h ^ (h >>> 13), 3266489909); h ^= h >>> 16; return (h >>> 0) / 4294967296; }; }

  // ---- Geometría de la cara ----------------------------------------------------
  // Centro x = 300. Coronilla ~150, ojos ~318, boca ~424, barbilla ~474.
  function faceShape(c) {
    const j = c.jaw, k = c.cheek, X = (x, f) => 300 + (x - 300) * f;
    return `M${X(196, k)},250 C${X(198, k)},200 ${X(240, k)},168 300,166 C${X(360, k)},168 ${X(402, k)},200 ${X(404, k)},250 `
      + `L${X(406, k)},318 C${X(408, k)},350 ${X(402, j)},378 ${X(392, j)},404 `
      + `C${X(380, j)},432 ${X(356, j)},456 ${X(330, j)},470 C${X(318, j)},477 ${X(282, j)},477 ${X(270, j)},470 `
      + `C${X(244, j)},456 ${X(220, j)},432 ${X(208, j)},404 C${X(198, j)},378 ${X(192, k)},350 ${X(194, k)},318 Z`;
  }

  // ---- Cuerpo y ropa ------------------------------------------------------------
  function neck(c) {
    let g = P("M252,420 L250,548 Q300,580 350,548 L348,420 Z", c.skin);
    g += F("M252,440 Q300,500 348,440 L348,500 Q300,530 252,500 Z", c.sh, 'opacity=".85"');
    g += L("M268,520 Q284,532 292,548", 2, c.sh2, 'opacity=".7"');
    return g;
  }
  function clothes(id, c) {
    let g = "";
    if (id === "adri") {
      // Sudadera negra con capucha, camiseta blanca, cordones
      g += P("M60,800 C66,690 112,620 196,590 L252,556 Q300,600 348,556 L404,590 C488,620 534,690 540,800 Z", "#1d1d21");
      g += F("M80,800 C88,720 120,660 176,628 C168,690 176,750 190,800 Z", "#111114");
      g += F("M520,800 C512,720 480,660 424,628 C432,690 424,750 410,800 Z", "#2a2a30");
      g += P("M196,592 C200,540 240,520 262,540 Q300,600 338,540 C360,520 400,540 404,592 C380,610 350,620 300,622 C250,620 220,610 196,592 Z", "#26262b");
      g += L("M214,590 C240,604 270,612 300,612 C330,612 360,604 386,590", 2.5, "#0c0c0e");
      g += P("M262,552 Q300,600 338,552 L330,546 Q300,580 270,546 Z", "#f1efea", 3);
      g += L("M276,606 C272,650 268,690 270,720", 4, "#e8e5df"); g += L("M324,606 C328,650 332,690 330,720", 4, "#e8e5df");
      g += P("M265,718 h10 v18 h-10 Z", "#b9b9bf", 2) + P("M325,718 h10 v18 h-10 Z", "#b9b9bf", 2);
      g += L("M200,800 L214,736 L386,736 L400,800", 3, "#0c0c0e");
      g += L("M150,700 C170,690 180,670 186,650", 2.5, "#0c0c0e") + L("M450,700 C430,690 420,670 414,650", 2.5, "#3a3a40");
    }
    if (id === "victor") {
      // Camiseta blanca + chaqueta marrón con bloques crema y negro (abierta)
      g += P("M232,800 L236,600 Q300,628 364,600 L368,800 Z", "#f3f1ec");
      g += P("M246,566 Q300,610 354,566 L360,586 Q300,630 240,586 Z", "#1b1b1d", 3);
      for (const s of [-1, 1]) {
        const x = v => 300 + s * (v - 300);
        g += P(`M${x(60)},800 C${x(66)},690 ${x(110)},622 ${x(196)},590 L${x(246)},560 L${x(262)},600 L${x(276)},800 Z`, "#5a3a26");
        g += F(`M${x(70)},800 C${x(76)},740 ${x(92)},700 ${x(118)},670 L${x(150)},690 C${x(128)},720 ${x(116)},760 ${x(112)},800 Z`, "#e9dcc2");
        g += F(`M${x(112)},800 C${x(116)},760 ${x(128)},720 ${x(150)},690 L${x(176)},706 C${x(158)},736 ${x(150)},770 ${x(150)},800 Z`, "#141416");
        g += P(`M${x(246)},560 L${x(218)},586 L${x(250)},650 L${x(262)},600 Z`, "#4a2f1f", 3);
        g += L(`M${x(262)},610 L${x(272)},800`, 3, "#2a1a10");
      }
      g += L("M296,640 v150", 2, "#c9c4ba", 'stroke-dasharray="3 5"');
    }
    if (id === "aleix") {
      // Sudadera de bloques (granate / franja blanca / verde), correa y riñonera, cámara, auriculares
      g += P("M60,800 C66,690 112,620 196,590 L252,556 Q300,600 348,556 L404,590 C488,620 534,690 540,800 Z", "#6b1f2b");
      g += F("M64,744 C66,730 70,716 76,704 L524,704 C530,716 534,730 536,744 Z", "#efeae0");
      g += F("M62,800 C62,780 63,760 64,744 L536,744 C537,760 538,780 538,800 Z", "#355a35");
      g += L("M64,744 L536,744 M76,704 L524,704", 3);
      g += F("M80,700 C90,660 120,630 170,606 C160,640 160,670 164,700 Z", "#4f1520");
      g += P("M262,552 Q300,600 338,552 L330,546 Q300,580 270,546 Z", "#151517", 3);
      g += P("M410,596 L428,610 L190,800 L160,800 Z", "#7a5230", 3);
      g += P("M170,736 C176,712 250,700 300,708 C312,730 306,770 296,792 C240,800 186,790 170,770 Z", "#8a5d36");
      g += L("M184,744 C220,734 270,730 296,736", 2.5, "#5a3a20") + P("M286,738 h14 v10 h-14 Z", "#c9c2b0", 2);
      g += L("M250,600 C244,640 246,680 250,706", 3, "#1a1a1a") + L("M350,600 C356,640 354,680 350,706", 3, "#1a1a1a");
      g += P("M232,706 h136 a8,8 0 0 1 8,8 v62 a8,8 0 0 1 -8,8 h-136 a8,8 0 0 1 -8,-8 v-62 a8,8 0 0 1 8,-8 Z", "#2b2b2e");
      g += P("M244,700 h40 v8 h-40 Z", "#3a3a3e", 2) + `<circle cx="318" cy="745" r="27" fill="#161618" stroke="${INK}" stroke-width="3"/><circle cx="318" cy="745" r="17" fill="#2f3a55"/><circle cx="312" cy="739" r="5" fill="#cfe0ff" opacity=".8"/>`;
      g += `<rect x="244" y="722" width="22" height="12" fill="#cfcfcf"/>`;
      g += P("M214,560 C206,600 240,640 300,642 C360,640 394,600 386,560 C396,612 356,662 300,664 C244,662 204,612 214,560 Z", "#f4f4f2", 3);
      g += P("M196,548 C182,566 188,600 206,612 L226,598 C212,586 210,568 218,556 Z", "#f4f4f2", 3);
      g += P("M404,548 C418,566 412,600 394,612 L374,598 C388,586 390,568 382,556 Z", "#f4f4f2", 3);
    }
    if (id === "gabriel") {
      // Hombros musculados + camiseta de tirantes negra
      g += P("M44,800 C46,700 90,632 178,606 L252,560 Q300,592 348,560 L422,606 C510,632 554,700 556,800 Z", c.skin);
      g += F("M60,800 C64,720 94,668 150,640 C140,700 142,760 150,800 Z", c.sh, 'opacity=".9"');
      g += F("M540,800 C536,720 506,668 450,640 C462,700 460,760 452,800 Z", c.sh, 'opacity=".55"');
      g += L("M128,700 C150,672 170,660 196,656", 2.5, c.sh2) + L("M472,700 C450,672 430,660 404,656", 2.5, c.sh2);
      g += L("M200,612 C230,600 262,600 290,612", 2.5, c.sh2) + L("M400,612 C370,600 338,600 310,612", 2.5, c.sh2);
      g += P("M178,800 C182,712 196,660 214,620 L238,610 C250,650 272,672 300,674 C328,672 350,650 362,610 L386,620 C404,660 418,712 422,800 Z", "#141416");
      g += F("M200,800 C204,730 214,690 228,650 C240,700 246,750 248,800 Z", "#050506");
      g += L("M250,736 Q300,756 350,736", 2.5, "#333") + L("M300,700 v100", 2, "#2a2a2c");
      g += P("M214,620 L232,566 L250,570 L238,612 Z", "#141416", 3) + P("M386,620 L368,566 L350,570 L362,612 Z", "#141416", 3);
    }
    return g;
  }

  // ---- Pelo -----------------------------------------------------------------------
  function strands(R, n, x0, x1, y0, y1, col, sw, curve = 0) {
    let g = "";
    for (let i = 0; i < n; i++) {
      const x = x0 + (x1 - x0) * R(), y = y0 + (y1 - y0) * R() * 0.3, len = (y1 - y0) * (0.4 + R() * 0.6);
      const bend = (R() - 0.5) * 30 + curve;
      g += L(`M${x.toFixed(1)},${y.toFixed(1)} q${bend.toFixed(1)},${(len / 2).toFixed(1)} ${(bend * 0.4).toFixed(1)},${len.toFixed(1)}`, sw, col, 'opacity=".55"');
    }
    return g;
  }
  function hairBack(id, c, R) {
    if (id === "victor") {
      let g = P("M188,250 C180,180 232,128 300,126 C368,128 420,180 412,250 C420,330 430,430 444,540 C450,590 440,630 420,640 C400,612 384,600 372,600 C366,560 360,520 356,480 L244,480 C240,520 234,560 228,600 C216,600 200,612 180,640 C160,630 150,590 156,540 C170,430 180,330 188,250 Z", c.hair);
      g += strands(R, 30, 170, 430, 300, 640, c.hairHi, 2.2);
      return g;
    }
    if (id === "aleix") {
      let g = P("M184,250 C172,176 230,120 300,118 C370,120 428,176 416,250 C426,320 440,420 452,520 C462,580 448,640 430,660 C414,640 400,630 384,628 C376,590 370,540 364,490 L236,490 C230,540 224,590 216,628 C200,630 186,640 170,660 C152,640 138,580 148,520 C160,420 174,320 184,250 Z", c.hair);
      g += L("M152,560 q-10,24 6,46 q-12,22 6,44", 3, c.hairMid) + L("M448,560 q10,24 -6,46 q12,22 -6,44", 3, c.hairMid);
      g += strands(R, 30, 160, 440, 300, 660, c.hairHi, 2.2, 8);
      return g;
    }
    return "";
  }
  function hairFront(id, c, R) {
    let g = "";
    if (id === "adri") {
      // Corto, laterales degradados, volumen arriba
      g += F("M194,300 C188,250 192,214 206,196 L214,268 C208,280 200,292 194,300 Z", c.hairMid, 'opacity=".75"');
      g += F("M406,300 C412,250 408,214 394,196 L386,268 C392,280 400,292 406,300 Z", c.hairMid, 'opacity=".75"');
      g += P("M200,236 C190,170 236,118 296,112 C334,100 364,104 392,122 C420,142 426,186 404,236 C396,214 384,202 370,198 C372,214 364,224 352,226 C350,212 340,200 326,196 C322,210 312,218 300,220 C296,206 286,196 272,194 C266,206 256,212 244,212 C240,200 230,194 220,196 C212,208 206,222 200,236 Z", c.hair);
      g += P("M236,150 C246,108 286,92 320,98 C300,104 290,116 284,132 C270,122 252,128 236,150 Z", c.hairMid, 3);
      g += P("M300,120 C330,90 374,94 396,118 C372,112 352,118 340,134 C330,124 314,120 300,120 Z", c.hairMid, 3);
      g += L("M250,170 C270,140 300,128 330,126", 2.5, c.hairHi) + L("M300,170 C320,148 346,140 372,144", 2.5, c.hairHi) + L("M228,200 C236,180 250,166 266,158", 2, c.hairHi);
      g += strands(R, 14, 220, 390, 120, 200, c.hairHi, 1.6, -10);
    }
    if (id === "victor") {
      for (const sd of [-1, 1]) {
        const x = v => (300 + sd * (v - 300)).toFixed(1);
        g += P(`M300,124 C${x(250)},126 ${x(204)},158 ${x(192)},210 C${x(182)},262 ${x(184)},332 ${x(190)},392 C${x(196)},444 ${x(208)},470 ${x(236)},498 C${x(224)},460 ${x(216)},400 ${x(216)},330 C${x(216)},268 ${x(226)},214 ${x(246)},182 C${x(262)},158 ${x(282)},144 300,138 Z`, c.hair);
        g += L(`M${x(292)},142 C${x(262)},160 ${x(238)},200 ${x(228)},260`, 2.2, c.hairHi) + L(`M${x(206)},230 C${x(198)},300 ${x(202)},380 ${x(218)},470`, 2.2, c.hairHi) + L(`M${x(270)},140 C${x(236)},160 ${x(214)},200 ${x(204)},250`, 1.6, c.hairMid);
      }
    }
    if (id === "aleix") {
      for (const sd of [-1, 1]) {
        const x = v => (300 + sd * (v - 300)).toFixed(1);
        g += P(`M300,124 C${x(250)},126 ${x(204)},158 ${x(192)},210 C${x(182)},262 ${x(184)},332 ${x(190)},392 C${x(196)},444 ${x(208)},490 ${x(236)},518 C${x(224)},460 ${x(216)},400 ${x(216)},330 C${x(216)},268 ${x(226)},214 ${x(246)},182 C${x(262)},158 ${x(282)},144 300,138 Z`, c.hair);
        g += L(`M${x(292)},142 C${x(262)},160 ${x(238)},200 ${x(228)},260`, 2.2, c.hairHi) + L(`M${x(206)},230 C${x(198)},300 ${x(202)},380 ${x(218)},490`, 2.2, c.hairHi) + L(`M${x(270)},140 C${x(236)},160 ${x(214)},200 ${x(204)},250`, 1.6, c.hairMid);
      }
      g += L("M214,250 q-8,40 0,80 q-10,40 4,90", 2.5, c.hairMid) + L("M386,250 q8,40 0,80 q10,40 -4,90", 2.5, c.hairMid);
    }
    if (id === "gabriel") {
      // Despeinado, flequillo con puntas, volumen arriba
      g += P("M196,268 C184,200 214,140 270,124 C300,104 350,110 380,134 C414,158 424,214 404,270 C400,244 392,230 382,224 L380,256 C370,236 360,226 348,222 L350,262 C338,240 324,230 310,228 L304,270 C296,246 284,232 270,228 L262,262 C254,240 244,232 232,230 L226,258 C218,240 210,234 202,236 Z", c.hair);
      g += P("M190,214 C176,196 178,176 192,168 C188,150 200,134 218,134 C222,114 244,102 264,108 C276,90 304,88 320,100 C340,88 368,94 378,112 C398,112 414,128 414,146 C430,158 430,180 418,194 C420,206 416,216 410,224 C396,196 360,170 300,168 C246,168 206,190 190,214 Z", c.hairMid, 3);
      g += P("M300,168 C276,180 262,200 256,236 C248,214 236,206 222,206 C236,186 264,172 300,168 Z", c.hair, 2.5) + P("M300,168 C330,176 352,196 364,226 C368,208 378,198 392,196 C374,180 340,168 300,168 Z", c.hair, 2.5);
      g += L("M250,160 C270,142 300,134 330,138", 2.5, c.hairHi) + L("M300,190 C316,170 340,160 366,162", 2.5, c.hairHi) + L("M236,200 C246,184 262,176 280,174", 2, c.hairHi);
      g += strands(R, 16, 210, 400, 130, 250, c.hairHi, 1.6, 6);
    }
    return g;
  }

  // ---- Cara ------------------------------------------------------------------------
  function face(id, c) {
    let g = "";
    for (const s of [-1, 1]) {
      const x = v => 300 + s * (v - 300) * c.cheek;
      g += P(`M${x(400)},290 C${x(428)},276 ${x(436)},310 ${x(430)},336 C${x(426)},360 ${x(414)},372 ${x(400)},368 Z`, c.skin, 3.5);
      g += L(`M${x(408)},300 C${x(422)},300 ${x(424)},330 ${x(412)},350`, 2.5, c.sh2);
    }
    g += P(faceShape(c), c.skin);
    const k = c.cheek, j = c.jaw, X = (x, f) => 300 + (x - 300) * f;
    g += F(`M${X(198, k)},300 C${X(200, k)},360 ${X(214, j)},410 ${X(250, j)},450 C${X(268, j)},466 ${X(284, j)},474 300,476 C${X(270, j)},440 ${X(236, j)},400 ${X(226, k)},330 C${X(222, k)},300 ${X(220, k)},270 ${X(226, k)},240 Z`, c.sh, 'opacity=".75"');
    g += F(`M${X(360, k)},340 C${X(380, k)},334 ${X(392, k)},350 ${X(388, k)},370 C${X(372, k)},366 ${X(362, k)},356 ${X(360, k)},340 Z`, c.hl, 'opacity=".55"');
    const n = c.nose || 1;
    g += L(`M284,300 C286,330 ${290 - 6 * n},${352 + 10 * n} ${282 - 6 * n},${372 + 8 * n}`, 2.5, c.sh2, 'opacity=".8"');
    g += F(`M${282 - 6 * n},${372 + 8 * n} C290,${386 + 8 * n} 310,${386 + 8 * n} ${318 + 4 * n},${374 + 8 * n} C312,${380 + 8 * n} 300,${380 + 8 * n} 290,${378 + 8 * n} Z`, c.sh2, 'opacity=".75"');
    g += L(`M${280 - 6 * n},${374 + 8 * n} q-6,8 4,12`, 3) + L(`M${320 + 4 * n},${376 + 8 * n} q6,8 -4,12`, 3);
    g += L(`M302,340 C310,350 314,364 312,${374 + 6 * n}`, 4, c.hl, 'opacity=".7"');
    return g;
  }

  function beard(c, R) {
    const j = c.jaw, X = x => 300 + (x - 300) * j;
    let g = "";
    if (c.beard === "full") {
      g += P(`M${X(200)},330 C${X(200)},380 ${X(214)},420 ${X(240)},452 C${X(262)},480 ${X(282)},494 300,496 C${X(318)},494 ${X(338)},480 ${X(360)},452 C${X(386)},420 ${X(400)},380 ${X(400)},330 C${X(394)},362 ${X(382)},388 ${X(366)},404 C${X(352)},394 ${X(336)},390 ${X(322)},398 C${X(314)},414 ${X(286)},414 ${X(278)},398 C${X(264)},390 ${X(248)},394 ${X(234)},404 C${X(218)},388 ${X(206)},362 ${X(200)},330 Z`, c.hair, 3.5);
      g += P("M262,404 C270,392 290,390 300,396 C310,390 330,392 338,404 C326,410 312,410 300,406 C288,410 274,410 262,404 Z", c.hair, 3);
      for (let i = 0; i < 70; i++) { const a = 0.25 + R() * (Math.PI - 0.5), rr = 40 + R() * 45; const x = 300 + Math.cos(a) * rr * 1.2, y = 418 + Math.sin(a) * rr * 0.75; g += L(`M${x.toFixed(1)},${y.toFixed(1)} l${(R() * 4 - 2).toFixed(1)},6`, 1.5, c.hairHi, 'opacity=".5"'); }
    }
    if (c.beard === "stubble") {
      g += F(`M${X(204)},350 C${X(210)},400 ${X(240)},452 300,474 C${X(360)},452 ${X(390)},400 ${X(396)},350 C${X(384)},392 ${X(350)},420 300,422 C${X(250)},420 ${X(216)},392 ${X(204)},350 Z`, c.hair, 'opacity=".28"');
      for (let i = 0; i < 160; i++) { const x = 216 + R() * 168, y = 380 + R() * 90; if (Math.abs(x - 300) < 42 && y < 432) continue; g += `<circle cx="${x.toFixed(1)}" cy="${y.toFixed(1)}" r="1.2" fill="${c.hair}" opacity=".6"/>`; }
      g += F("M270,402 C284,396 316,396 330,402 C316,406 284,406 270,402 Z", c.hair, 'opacity=".45"');
    }
    if (c.beard === "goatee") {
      g += F("M268,404 C280,396 292,396 300,400 C308,396 320,396 332,404 C320,402 310,402 300,403 C290,402 280,402 268,404 Z", c.hair, `stroke="${c.hair}" stroke-width="3"`);
      g += P("M282,440 C284,466 292,480 300,482 C308,480 316,466 318,440 C310,448 290,448 282,440 Z", c.hair, 3);
    }
    return g;
  }

  // ---- Rasgos y expresiones ------------------------------------------------------------
  function eyes(c, expr) {
    let g = "";
    const big = c.glasses === "round" ? 1.06 : 1;
    for (const s of [-1, 1]) {
      const cx = 300 + s * 50 * c.cheek, cy = 318;
      const w = 30 * big, open = expr === "sorprendido" ? 15 : expr === "contento" ? 8 : 11.5;
      const al = `M${cx - w},${cy + 2} C${cx - w * 0.6},${cy - open - 2} ${cx + w * 0.5},${cy - open - 4} ${cx + w},${cy - 1} C${cx + w * 0.55},${cy + open * 0.8} ${cx - w * 0.5},${cy + open * 0.8} ${cx - w},${cy + 2} Z`;
      g += F(al, "#f7f1ea");
      const id = `pe${uid++}`;
      g += `<clipPath id="${id}"><path d="${al}"/></clipPath>`;
      const ir = expr === "sorprendido" ? 10 : 12;
      g += `<g clip-path="url(#${id})"><circle cx="${cx}" cy="${cy + 1}" r="${ir}" fill="${c.eye}"/><circle cx="${cx}" cy="${cy + 1}" r="${ir * 0.5}" fill="#0c0705"/>`
        + `<path d="M${cx - ir},${cy - 2} A${ir},${ir} 0 0 1 ${cx + ir},${cy - 2}" fill="rgba(0,0,0,.35)"/>`
        + `<circle cx="${cx + 4}" cy="${cy - 4}" r="3.2" fill="#fff"/><circle cx="${cx - 4}" cy="${cy + 5}" r="1.5" fill="#fff" opacity=".8"/>`
        + F(`M${cx - w},${cy - 20} L${cx + w},${cy - 20} L${cx + w},${cy - open * 0.55} C${cx},${cy - open - 2} ${cx},${cy - open - 2} ${cx - w},${cy - open * 0.2} Z`, "rgba(120,70,50,.25)") + `</g>`;
      g += L(`M${cx - w - 2},${cy + 3} C${cx - w * 0.6},${cy - open - 3} ${cx + w * 0.5},${cy - open - 5} ${cx + w + 3},${cy - 2}`, 4.5);
      g += L(`M${cx - w * 0.7},${cy - open - 9} C${cx - w * 0.2},${cy - open - 14} ${cx + w * 0.4},${cy - open - 14} ${cx + w * 0.85},${cy - open - 7}`, 2, c.sh2);
      g += L(`M${cx - w * 0.6},${cy + open * 0.75} C${cx - w * 0.1},${cy + open * 0.95} ${cx + w * 0.4},${cy + open * 0.9} ${cx + w * 0.8},${cy + open * 0.5}`, 1.8, c.sh2);
      if (expr === "contento") g += L(`M${cx - w * 0.6},${cy + 14} C${cx - w * 0.2},${cy + 18} ${cx + w * 0.3},${cy + 18} ${cx + w * 0.7},${cy + 12}`, 1.8, c.sh2);
      g += F(`M${cx - w * 0.7},${cy + 12} C${cx - w * 0.2},${cy + 20} ${cx + w * 0.4},${cy + 20} ${cx + w * 0.8},${cy + 10} C${cx + w * 0.4},${cy + 16} ${cx - w * 0.2},${cy + 16} ${cx - w * 0.7},${cy + 12} Z`, c.sh, 'opacity=".5"');
    }
    return g;
  }
  function brows(c, expr, id) {
    let g = "";
    const thick = id === "adri" ? 9 : id === "aleix" ? 8 : 6;
    for (const s of [-1, 1]) {
      const cx = 300 + s * 50 * c.cheek;
      const lift = expr === "sorprendido" ? -10 : 0;
      const inner = expr === "preocupado" ? -9 : expr === "contento" ? -2 : (id === "adri" ? 3 : 0);
      const outer = expr === "preocupado" ? 5 : 0;
      const xi = cx - s * 30, xo = cx + s * 36;
      const yi = 284 + lift + inner, yo = 286 + lift + outer;
      g += F(`M${xi},${yi + thick * 0.5} C${cx - s * 8},${yi - 8 + lift * 0.2} ${cx + s * 18},${yo - 10} ${xo},${yo + 2} C${cx + s * 18},${yo - 3} ${cx - s * 8},${yi - 1} ${xi},${yi + thick} Z`, c.brow, `stroke="${c.brow}" stroke-width="${thick * 0.55}" stroke-linejoin="round"`);
    }
    return g;
  }
  function mouth(c, expr) {
    let g = "";
    const y = 424;
    if (expr === "contento") {
      g += P(`M262,${y - 6} C280,${y + 18} 320,${y + 18} 340,${y - 8} C322,${y - 2} 280,${y - 2} 262,${y - 6} Z`, "#7a2a22", 3);
      g += F(`M270,${y - 4} C290,${y + 2} 312,${y + 2} 332,${y - 6} L330,${y} C312,${y + 6} 290,${y + 6} 272,${y} Z`, "#fbf6ee");
      g += L(`M252,${y - 10} q6,4 10,4`, 2, c.sh2) + L(`M350,${y - 12} q-6,4 -10,4`, 2, c.sh2);
      g += L(`M240,${y - 30} C250,${y - 22} 256,${y - 14} 258,${y - 8}`, 2, c.sh2, 'opacity=".6"') + L(`M362,${y - 32} C352,${y - 24} 346,${y - 16} 344,${y - 10}`, 2, c.sh2, 'opacity=".6"');
    } else if (expr === "sorprendido") {
      g += P(`M286,${y - 6} C286,${y - 16} 314,${y - 16} 314,${y - 6} C316,${y + 14} 284,${y + 14} 286,${y - 6} Z`, "#5e1e18", 3);
      g += F(`M290,${y + 6} C296,${y + 2} 306,${y + 2} 310,${y + 6} C306,${y + 10} 294,${y + 10} 290,${y + 6} Z`, "#c85a50");
    } else if (expr === "preocupado") {
      g += L(`M272,${y + 2} C286,${y - 6} 314,${y - 6} 330,${y + 4}`, 3.5);
      g += F(`M280,${y + 8} C292,${y + 14} 310,${y + 14} 322,${y + 8} C310,${y + 18} 292,${y + 18} 280,${y + 8} Z`, c.sh2, 'opacity=".6"');
    } else {
      g += L(`M270,${y} C284,${y + 4} 316,${y + 4} 332,${y - 1}`, 3.5);
      g += L(`M274,${y - 1} C288,${y - 6} 296,${y - 6} 300,${y - 3} C304,${y - 6} 314,${y - 6} 328,${y - 2}`, 1.8, c.sh2, 'opacity=".7"');
      g += F(`M282,${y + 8} C292,${y + 14} 310,${y + 14} 320,${y + 8} C310,${y + 18} 292,${y + 18} 282,${y + 8} Z`, c.sh2, 'opacity=".55"');
    }
    return g;
  }
  function glasses(c) {
    const kind = c.glasses; let g = "";
    const lens = (cx, cy) => kind === "round" ? `M${cx - 38},${cy} a38,37 0 1 0 76,0 a38,37 0 1 0 -76,0 Z`
      : `M${cx - 44},${cy - 26} h88 a8,8 0 0 1 8,8 v36 a12,12 0 0 1 -12,12 h-80 a12,12 0 0 1 -12,-12 v-36 a8,8 0 0 1 8,-8 Z`;
    const frame = kind === "black" ? "#121214" : kind === "round" ? "#b89a62" : "#d7dde0";
    const sw = kind === "black" ? 8 : kind === "round" ? 3.5 : 5;
    for (const s of [-1, 1]) {
      const cx = 300 + s * 52 * c.cheek, cy = 322;
      g += `<path d="${lens(cx, cy)}" fill="rgba(220,235,245,.12)" stroke="${INK}" stroke-width="${sw + 3}"/>`;
      g += `<path d="${lens(cx, cy)}" fill="none" stroke="${frame}" stroke-width="${sw}"/>`;
      g += L(`M${cx + s * 10 - 20},${cy - 14} l22,-8`, 3, "#ffffff", 'opacity=".55"');
      g += L(`M${cx + s * (kind === "round" ? 38 : 52)},${cy - 10} L${300 + s * 108 * c.cheek},${cy - 16}`, sw, frame);
    }
    g += L(`M${300 - (kind === "round" ? 14 : 8)},318 Q300,308 ${300 + (kind === "round" ? 14 : 8)},318`, sw, frame);
    g += L(`M${300 - 96 * c.cheek},356 h40 M${300 + 56 * c.cheek},356 h40`, 3, c.sh, 'opacity=".5"');
    return g;
  }

  // ---- Composición -----------------------------------------------------------------------
  // ---- Secundarios: silueta a contraluz (hasta tener su ilustración) -------------------
  // Para sustituirla basta con dejar game/assets/portraits/<id>_neutral.png o .webp
  const NPC = {
    valero: { rim: "#f3d9a4", hat: "baker", stache: true, apron: true },
    dalmau: { rim: "#f0a43a", hat: "slick", lapels: true, rx: 126, ry: 190 },
    joan: { rim: "#6fb6e8", hat: "fringe", specs: true, rx: 162, ry: 168, cy: 430 },
  };
  function silhouette(id) {
    const n = NPC[id]; if (!n) return "";
    const cy = n.cy || 400, head = `<ellipse cx="512" cy="${cy}" rx="${n.rx || 148}" ry="${n.ry || 182}"/>`;
    const ears = `<ellipse cx="362" cy="420" rx="26" ry="44"/><ellipse cx="662" cy="420" rx="26" ry="44"/>`;
    const neckS = `<path d="M452,520 C456,580 446,620 424,660 L600,660 C578,620 568,580 572,520 Z"/>`;
    const body = `<path d="M90,1024 C110,800 220,700 400,660 C450,650 480,640 512,640 C544,640 574,650 624,660 C804,700 914,800 934,1024 Z"/>`;
    let hat = "";
    if (n.hat === "baker") hat = `<path d="M352,330 C340,230 380,170 512,160 C644,170 684,230 672,330 Z"/><rect x="346" y="310" width="332" height="44" rx="14"/>`;
    if (n.hat === "cap") hat = `<path d="M360,330 C350,210 420,170 512,168 C610,170 672,220 668,320 Z"/><path d="M380,316 C470,300 620,300 720,330 C700,352 620,350 520,346 C440,344 400,340 380,316 Z"/>`;
    if (n.hat === "slick") hat = `<path d="M392,330 C380,220 440,196 512,194 C600,196 650,230 642,330 C662,380 676,470 650,540 C640,500 630,450 612,420 C560,330 470,330 412,420 C396,450 388,500 378,540 C352,470 372,380 392,330 Z"/>`;
    if (n.hat === "fringe") hat = `<path d="M352,440 C348,400 352,380 362,370 L372,470 Z"/><path d="M672,440 C676,400 672,380 662,370 L652,470 Z"/>`;
    if (n.hat === "beanie") hat = `<path d="M354,350 C330,190 430,140 512,140 C600,140 700,190 670,350 Z"/>`;
    const shape = head + ears + neckS + body + hat;
    const rimC = n.rim;
    let extra = "";
    if (n.stache) extra += `<path d="M450,486 C480,470 500,478 512,488 C524,478 544,470 574,486 C560,508 530,506 512,498 C494,506 464,508 450,486 Z" fill="${rimC}" opacity=".22"/>`;
    if (n.apron) extra += `<path d="M330,1024 L380,700 M694,1024 L644,700" stroke="${rimC}" stroke-width="10" opacity=".35" fill="none"/><path d="M360,860 L664,860 L690,1024 L334,1024 Z" fill="#fff" opacity=".07"/>`;
    if (n.strings) extra += `<path d="M480,660 L470,800 M544,660 L554,800" stroke="${rimC}" stroke-width="7" opacity=".5" fill="none"/>`;
    if (n.lapels) extra += `<path d="M430,660 L512,860 L594,660" stroke="${rimC}" stroke-width="8" opacity=".45" fill="none"/><path d="M498,700 L526,700 L534,860 L512,890 L490,860 Z" fill="${rimC}" opacity=".25"/>`;
    if (n.specs) extra += `<g fill="none" stroke="${rimC}" stroke-width="7" opacity=".8"><circle cx="462" cy="${cy + 22}" r="34"/><circle cx="562" cy="${cy + 22}" r="34"/><path d="M496,${cy + 20} L528,${cy + 20}"/></g><path d="M400,${cy - 120} C450,${cy - 160} 560,${cy - 168} 640,${cy - 130}" stroke="${rimC}" stroke-width="3" opacity=".35" fill="none"/>`;
    if (n.strap) extra += `<path d="M330,700 L620,1024" stroke="${rimC}" stroke-width="26" opacity=".18" fill="none"/>`;
    // ojos: dos destellos que apenas se ven
    extra += `<g fill="${rimC}" opacity=".55"><ellipse cx="458" cy="${cy + 20}" rx="16" ry="5"/><ellipse cx="566" cy="${cy + 20}" rx="16" ry="5"/></g>`;
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024">
<defs><linearGradient id="sf${id}" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#3b3352"/><stop offset=".55" stop-color="#211b30"/><stop offset="1" stop-color="#100c18"/></linearGradient>
<filter id="gl${id}" x="-20%" y="-20%" width="140%" height="140%"><feGaussianBlur stdDeviation="10"/></filter></defs>
<g fill="none" stroke="${rimC}" stroke-width="26" opacity=".55" filter="url(#gl${id})">${shape}</g>
<g fill="url(#sf${id})" stroke="${rimC}" stroke-width="5">${shape}</g>
<g fill="url(#sf${id})">${head}${neckS}${hat}</g>
${extra}</svg>`;
  }

  function svg(id, expr = "neutral") {
    const c = C[id]; if (!c) return silhouette(id);
    let g = "";
    g += hairBack(id, c, rng(id.length * 977 + 13));
    g += neck(c);
    g += clothes(id, c);
    g += face(id, c);
    g += beard(c, rng(id.length * 31));
    g += eyes(c, expr);
    g += brows(c, expr, id);
    g += mouth(c, expr);
    g += hairFront(id, c, rng(id.length * 71 + 5));
    g += glasses(c);
    if (expr === "sorprendido") g += L("M440,180 l18,-20 M456,214 l26,-6 M430,150 l4,-26", 5, "#fff", 'opacity=".9"');
    if (expr === "preocupado") g += F("M426,262 c-8,14 -8,24 0,28 c8,-4 8,-14 0,-28 Z", "#bfe3ff", `stroke="${INK}" stroke-width="2.5"`);
    return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="40 90 520 710" width="520" height="710">${g}</svg>`;
  }
  const cache = {};
  function url(id, expr) {
    const k = id + "_" + expr; if (cache[k]) return cache[k];
    const s = svg(id, expr); if (!s) return "";
    return (cache[k] = "data:image/svg+xml;charset=utf-8," + encodeURIComponent(s));
  }
  return { svg, url, ids: Object.keys(C), exprs: ["neutral", "contento", "sorprendido", "preocupado"] };
})();
if (typeof module !== "undefined") module.exports = Portraits;
