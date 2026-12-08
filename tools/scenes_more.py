# -*- coding: utf-8 -*-
"""v2 course: new scenes, chapters, recurring characters, grammar focus, learner paths,
sound drills and the Yule Lads. scenes.py merges this into scenes.json.

Same scene format as scenes.py: dialogue speakers "A" = the other person, "U" = you.
All Icelandic here was written Dec 2026 and needs a native speaker's review.
"""

MORE = []

MORE.append(dict(
 id="um_mig", is_title="Hvaðan ertu?", en_title="Where are you from?", pic="🙋",
 npc=dict(role="Gunna", en="Gunna, at the hotel", g="f"),
 setting="Breakfast at the hotel. Gunna from the front desk sits down with her coffee and asks about you.",
 words=[("Bandaríkin","the United States","🇺🇸"),("Kanada","Canada","🇨🇦"),("að vinna","to work","💼"),("skrifstofa","office","🏢"),("kennari","teacher","🧑‍🏫"),("fjölskylda","family","👨‍👩‍👧"),("börn","children","🧒"),("heima","at home","🏠")],
 dialogue=[
  ("A","Góðan daginn! Svafstu vel?","Good morning! Did you sleep well?"),
  ("U","Já, takk. Mjög vel.","Yes, thanks. Very well."),
  ("A","Hvaðan ertu?","Where are you from?"),
  ("U","Ég er frá Bandaríkjunum.","I'm from the United States.", [("Ég er frá Kanada.","I'm from Canada.")]),
  ("A","Og hvað gerirðu?","And what do you do?"),
  ("U","Ég vinn á skrifstofu.","I work in an office.", [("Ég er kennari.","I'm a teacher.")]),
  ("A","Ertu hér með fjölskyldunni?","Are you here with your family?"),
  ("U","Nei, konan mín og börnin eru heima.","No, my wife and the kids are at home.", [("Já, með manninum mínum.","Yes, with my husband.")]),
  ("A","Gaman að kynnast þér. Ég heiti Gunna.","Nice to meet you. I'm Gunna."),
  ("U","Gaman að kynnast þér, Gunna.","Nice to meet you, Gunna."),
 ],
 tips=[
  ("frá + dative: Ísland → frá Íslandi, Bandaríkin → frá Bandaríkjunum.", ["Ég er frá Íslandi.", "Ég er frá Bandaríkjunum."]),
  ("Jobs need no “a”: Ég er kennari = I'm a teacher.", ["Ég er kennari.", "Ég er læknir."]),
 ],
 build=[("Ég er frá Bandaríkjunum.","I'm from the United States."),("Ég vinn á skrifstofu.","I work in an office."),("Gaman að kynnast þér.","Nice to meet you.")],
))

MORE.append(dict(
 id="bakari", is_title="Í bakaríinu", en_title="At the bakery", pic="🥐",
 npc=dict(role="Afgreiðslukona", en="Shop assistant", g="f"),
 setting="The smell of cardamom pulls you into a bakery on Laugavegur.",
 words=[("bakarí","bakery","🥐"),("brauð","bread","🍞"),("snúður","cinnamon roll","🌀"),("kleina","twisted doughnut","🥨"),("rúgbrauð","dark rye bread","🍞+🌋"),("kaka","cake","🍰"),("súkkulaði","chocolate","🍫"),("poki","bag","🛍️")],
 dialogue=[
  ("A","Hæ! Hvað má bjóða þér?","Hi! What can I get you?"),
  ("U","Ég ætla að fá tvo snúða, takk.","I'll have two cinnamon rolls, please."),
  ("A","Með súkkulaði?","With chocolate?"),
  ("U","Já, takk. Og eina kleinu.","Yes, please. And one kleina."),
  ("A","Eitthvað fleira?","Anything else?"),
  ("U","Nei, þetta er fínt. Hvað kostar þetta?","No, that's fine. How much is it?"),
  ("A","Það verða níu hundruð krónur. Viltu poka?","That'll be nine hundred krónur. Do you want a bag?"),
  ("U","Nei, takk. Ég borða þetta strax!","No, thanks. I'm eating this right away!"),
 ],
 tips=[
  ("Two of something: tveir (m), tvær (f), tvö (n). When it's the thing you're getting, masculine tveir becomes tvo.", ["tvo snúða", "tvær kleinur", "tvö brauð"]),
  ("Bakery classics: a snúður is a cinnamon roll, often with chocolate on top; a kleina is a twisted fried doughnut.", ["snúður", "kleina"]),
 ],
 build=[("Ég ætla að fá tvo snúða.","I'll have two cinnamon rolls."),("Eitthvað fleira?","Anything else?"),("Ég borða þetta strax.","I'm eating this right away.")],
))

MORE.append(dict(
 id="veitingastadur", is_title="Út að borða", en_title="Dinner out", pic="🍽️",
 npc=dict(role="Þjónn", en="Waiter", g="m"),
 setting="Your first proper dinner out in Reykjavík. You're two at the table.",
 words=[("matseðill","menu","📜"),("fiskur","fish","🐟"),("lambakjöt","lamb","🐑"),("súpa","soup","🍲"),("vatn","water","💧"),("reikningur","bill","🧾"),("borð","table","🪑"),("að mæla með","to recommend","👍")],
 dialogue=[
  ("A","Gott kvöld. Borð fyrir hvað marga?","Good evening. A table for how many?"),
  ("U","Fyrir tvo, takk.","For two, please."),
  ("A","Gjörið svo vel. Hér er matseðillinn.","This way, please. Here's the menu."),
  ("U","Hvað mælirðu með?","What do you recommend?"),
  ("A","Fiskur dagsins er mjög góður í kvöld.","The fish of the day is very good tonight."),
  ("U","Þá ætla ég að fá fiskinn.","Then I'll have the fish."),
  ("A","Og eitthvað að drekka?","And something to drink?"),
  ("U","Bara vatn, takk.","Just water, thanks."),
  ("U","Gætum við fengið reikninginn?","Could we have the bill?"),
  ("A","Já, auðvitað. Var allt í lagi?","Yes, of course. Was everything all right?"),
  ("U","Já, þetta var frábært!","Yes, it was great!"),
 ],
 tips=[
  ("“Hvað mælirðu með?” (what do you recommend?) works everywhere: food, hikes, pools.", ["Hvað mælirðu með?"]),
  ("Polite asking: “Gætum við fengið…?” = could we have…? The thing goes in the accusative: reikningurinn → reikninginn.", ["Gætum við fengið reikninginn?", "Gæti ég fengið vatn?"]),
 ],
 build=[("Fyrir tvo, takk.","For two, please."),("Hvað mælirðu með?","What do you recommend?"),("Gætum við fengið reikninginn?","Could we have the bill?")],
))

MORE.append(dict(
 id="bilaleiga", is_title="Á bílaleigunni", en_title="Renting a car", pic="🚙",
 npc=dict(role="Starfsmaður", en="Rental agent", g="m"),
 setting="Time to see the rest of the country. You pick up a rental car.",
 words=[("bíll","car","🚗"),("bílaleiga","car rental","🚗+🔑"),("ökuskírteini","driving licence","🪪"),("trygging","insurance","🛡️"),("lykill","key","🔑"),("sjálfskiptur","automatic","A"),("beinskiptur","manual","⚙️"),("möl","gravel","🪨")],
 dialogue=[
  ("A","Góðan daginn. Ertu með bókun?","Good morning. Do you have a booking?"),
  ("U","Já. Ég heiti Smith.","Yes. My name is Smith."),
  ("A","Má ég sjá ökuskírteinið?","May I see your driving licence?"),
  ("U","Gjörðu svo vel.","Here you go."),
  ("A","Viltu sjálfskiptan eða beinskiptan bíl?","Do you want an automatic or a manual car?"),
  ("U","Sjálfskiptan, takk.","Automatic, please."),
  ("A","Viltu auka tryggingu? Það er mikil möl á vegunum.","Do you want extra insurance? There's a lot of gravel on the roads."),
  ("U","Já, ég held það.","Yes, I think so."),
  ("A","Hér eru lyklarnir. Góða ferð!","Here are the keys. Have a good trip!"),
 ],
 tips=[
  ("Adjectives change with the noun's case: sjálfskiptur bíll (nominative), but Ég vil sjálfskiptan bíl (accusative).", ["sjálfskiptur bíll", "sjálfskiptan bíl"]),
  ("Outside town expect gravel roads and sheep on the road. “Farðu varlega” = drive carefully.", ["Farðu varlega!"]),
 ],
 build=[("Má ég sjá ökuskírteinið?","May I see your driving licence?"),("Sjálfskiptan, takk.","Automatic, please."),("Hér eru lyklarnir.","Here are the keys.")],
))

MORE.append(dict(
 id="lokad", is_title="Vegurinn er lokaður", en_title="The road is closed", pic="⛔",
 npc=dict(role="Jón", en="Jón, the bus driver", g="m"),
 setting="In Vík a sign says the road east is closed. In the café you spot a familiar face: Jón, who drove your bus from the airport.",
 words=[("vegur","road","🛣️"),("lokaður","closed","⛔"),("opinn","open","✅"),("veður","weather","🌦️"),("stormur","storm","🌪️"),("snjór","snow","❄️"),("spá","forecast","📈"),("að gista","to stay the night","🛌")],
 dialogue=[
  ("A","Nei, hæ! Er þetta ekki þú úr rútunni?","Hey, hi! Isn't that you from the bus?"),
  ("U","Jú! Jón, er það ekki?","Yes! Jón, isn't it?"),
  ("A","Jú. Hvert ertu að fara?","That's right. Where are you heading?"),
  ("U","Austur. En vegurinn er lokaður.","East. But the road is closed."),
  ("A","Já, það er stormur á Mýrdalssandi.","Yes, there's a storm on Mýrdalssandur."),
  ("U","Hvenær opnar hann aftur?","When does it open again?"),
  ("A","Kannski á morgun. Skoðaðu veðurspána á vedur.is.","Maybe tomorrow. Check the forecast on vedur.is."),
  ("U","Takk. Hvar get ég gist í nótt?","Thanks. Where can I stay tonight?"),
  ("A","Systir mín á gistiheimili hérna rétt hjá. Ég hringi í hana.","My sister has a guesthouse right near here. I'll call her."),
 ],
 tips=[
  ("Closed and open change with gender: vegurinn er lokaður (m), búðin er lokuð (f), safnið er lokað (n).", ["Vegurinn er lokaður.", "Búðin er lokuð."]),
  ("In winter, check vedur.is before every drive. Roads can close fast in a storm.", ["Hvernig er spáin?"]),
 ],
 build=[("Vegurinn er lokaður.","The road is closed."),("Hvenær opnar hann aftur?","When does it open again?"),("Hvar get ég gist í nótt?","Where can I stay tonight?")],
))

MORE.append(dict(
 id="gistiheimili", is_title="Á gistiheimilinu", en_title="The countryside guesthouse", pic="🏡",
 npc=dict(role="Sigga", en="Sigga, Jón's sister", g="f"),
 setting="Sigga's guesthouse sits alone under a mountain. It's dark by four o'clock.",
 words=[("gistiheimili","guesthouse","🏡"),("herbergi","room","🚪"),("rúm","bed","🛏️"),("sturta","shower","🚿"),("kvöldmatur","dinner","🍲"),("norðurljós","northern lights","🌌"),("heiðskírt","clear sky","✨"),("skýjað","cloudy","☁️")],
 dialogue=[
  ("A","Velkomin! Jón bróðir minn sagði mér frá þér.","Welcome! My brother Jón told me about you."),
  ("U","Takk kærlega. Áttu laust herbergi?","Thank you so much. Do you have a free room?"),
  ("A","Já, eitt herbergi með sturtu. Kvöldmatur er klukkan sjö.","Yes, one room with a shower. Dinner is at seven."),
  ("U","Frábært. Er hægt að sjá norðurljósin hér?","Great. Can you see the northern lights here?"),
  ("A","Ef það er heiðskírt, já. Ég banka á hurðina ef þau koma.","If the sky is clear, yes. I'll knock on your door if they come."),
  ("U","Takk! Ég vil ekki missa af þeim.","Thanks! I don't want to miss them."),
 ],
 tips=[
  ("Clear sky = heiðskírt. Cloudy = skýjað. The northern lights need both dark and a clear sky.", ["Það er heiðskírt.", "Það er skýjað."]),
  ("“Áttu…?” (do you have…?) comes from “eiga”, to own: Áttu laust herbergi?", ["Áttu laust herbergi?"]),
 ],
 build=[("Áttu laust herbergi?","Do you have a free room?"),("Er hægt að sjá norðurljósin hér?","Can you see the northern lights here?"),("Ég vil ekki missa af þeim.","I don't want to miss them.")],
))

MORE.append(dict(
 id="ganga", is_title="Í gönguferð", en_title="A guided hike", pic="🥾",
 npc=dict(role="Ari", en="Ari, the guide", g="m"),
 setting="Sigga's son Ari guides glacier walks. You join his group in the morning.",
 words=[("fjall","mountain","⛰️"),("jökull","glacier","🧊"),("foss","waterfall","💦"),("leiðsögumaður","guide","🧭"),("gönguskór","hiking boots","🥾"),("hálka","ice on the ground","⚠️"),("varlega","carefully","🐢"),("mynd","photo","📷")],
 dialogue=[
  ("A","Halló öll! Ég heiti Ari og ég er leiðsögumaðurinn ykkar í dag.","Hello everyone! I'm Ari and I'm your guide today."),
  ("U","Hvað er gangan löng?","How long is the hike?"),
  ("A","Um það bil þrír tímar. Við göngum upp að jöklinum.","About three hours. We walk up to the glacier."),
  ("U","Er hún erfið?","Is it hard?"),
  ("A","Nei, ekki mjög. En það er hálka, svo farið varlega.","No, not very. But it's icy, so go carefully."),
  ("U","Má ég taka mynd hérna?","May I take a photo here?"),
  ("A","Já, endilega! Sjáið þið fossinn þarna?","Yes, go ahead! Do you see the waterfall over there?"),
  ("U","Vá, hann er svo fallegur!","Wow, it's so beautiful!"),
 ],
 tips=[
  ("Talking to a group uses þið: farðu → farið, sjáðu → sjáið.", ["Farið varlega!", "Sjáið þið fossinn?"]),
  ("Things are he, she or it by grammatical gender: the waterfall (foss) is “hann”, the hike (ganga) is “hún”.", ["Hann er fallegur.", "Hún er erfið."]),
 ],
 build=[("Hvað er gangan löng?","How long is the hike?"),("Má ég taka mynd hérna?","May I take a photo here?"),("Hann er svo fallegur!","It's so beautiful!")],
))

MORE.append(dict(
 id="postkort", is_title="Póstkort heim", en_title="A postcard home", pic="💌",
 npc=dict(role="Póstkort", en="Your postcard", g="n"),
 setting="Back in Reykjavík you write a postcard home. Everything you tell is in the past.",
 words=[("í gær","yesterday","⏪"),("póstkort","postcard","💌"),("frímerki","stamp","📮"),("að sakna","to miss","💭"),("kveðja","greeting","👋"),("mánudagur","Monday","📅"),("að keyra","to drive","🚗"),("peysa","sweater","🧶")],
 dialogue=[
  ("U","Kæra fjölskylda!","Dear family!"),
  ("U","Ég kom til Reykjavíkur á mánudaginn.","I arrived in Reykjavík on Monday."),
  ("U","Ég borðaði fisk og keypti íslenska peysu.","I ate fish and bought an Icelandic sweater."),
  ("U","Í gær fór ég í sund og keyrði svo austur.","Yesterday I went swimming and then drove east."),
  ("U","Vegurinn lokaðist vegna storms, en ég sá norðurljósin!","The road closed because of a storm, but I saw the northern lights!"),
  ("U","Ég sakna ykkar. Bestu kveðjur.","I miss you. Best wishes."),
 ],
 tips=[
  ("Most verbs make the past with -aði, -ði or -ti: borða → borðaði, keyra → keyrði, kaupa → keypti.", ["Ég borðaði fisk.", "Ég keypti peysu."]),
  ("Some verbs change their vowel instead, like English sing → sang: fara → fór, sjá → sá, koma → kom.", ["Ég fór í sund.", "Ég sá norðurljósin!"]),
 ],
 build=[("Í gær fór ég í sund.","Yesterday I went swimming."),("Ég sá norðurljósin!","I saw the northern lights!"),("Ég sakna ykkar.","I miss you.")],
))

MORE.append(dict(
 id="hvad_gerdir", is_title="Hvað gerðirðu?", en_title="What did you do?", pic="🗣️",
 npc=dict(role="Helga", en="Helga, at the café", g="f"),
 setting="Your usual café. Helga recognises you and wants to hear about the trip.",
 words=[("helgi","weekend","📅"),("ferð","trip","🧳"),("gaman","fun","😄"),("þreyttur","tired","😴"),("að hitta","to meet","🤝"),("hestur","horse","🐴"),("bráðum","soon","⏳"),("lengur","longer","➕")],
 dialogue=[
  ("A","Hæ, þú aftur! Hvað gerðirðu um helgina?","Hi, you again! What did you do at the weekend?"),
  ("U","Ég fór austur til Víkur.","I went east to Vík."),
  ("A","Og hvernig var?","And how was it?"),
  ("U","Frábært! Ég fór í gönguferð og sá jökul.","Great! I went on a hike and saw a glacier."),
  ("A","Fórstu líka á hestbak?","Did you go horse riding too?"),
  ("U","Nei, en ég hitti marga hesta á veginum.","No, but I met lots of horses on the road."),
  ("A","Ha ha! Ætlarðu að fara heim bráðum?","Ha ha! Are you going home soon?"),
  ("U","Ég veit það ekki. Mig langar að vera lengur.","I don't know. I'd like to stay longer."),
 ],
 tips=[
  ("“Hvernig var?” (how was it?) Answer with var: Það var frábært, gaman, kalt…", ["Það var gaman.", "Það var kalt."]),
  ("Past-tense questions glue þú on too: fórst þú → fórstu, gerðir þú → gerðirðu.", ["Fórstu á hestbak?", "Hvað gerðirðu?"]),
 ],
 build=[("Ég fór austur til Víkur.","I went east to Vík."),("Það var frábært!","It was great!"),("Mig langar að vera lengur.","I'd like to stay longer.")],
))

MORE.append(dict(
 id="plon", is_title="Plön", en_title="Making plans", pic="🗺️",
 npc=dict(role="Gunna", en="Gunna, at the hotel", g="f"),
 setting="Checkout day. Gunna assumes you're flying home tomorrow.",
 words=[("að flytja","to move (house)","📦"),("íbúð","flat, apartment","🏢"),("mánuður","month","🗓️"),("næsta sumar","next summer","☀️"),("að læra","to learn","📚"),("vinkona","friend (female)","👭"),("að leigja","to rent","🔑"),("kannski","maybe","🤷")],
 dialogue=[
  ("A","Svo þú ferð heim á morgun?","So you're going home tomorrow?"),
  ("U","Nei! Ég ætla að vera lengur.","No! I'm going to stay longer."),
  ("A","Í alvöru? Hvað lengi?","Really? How long?"),
  ("U","Kannski í nokkra mánuði. Ég ætla að læra íslensku.","Maybe a few months. I'm going to learn Icelandic."),
  ("A","Frábært! Hvar ætlarðu að búa?","Great! Where are you going to live?"),
  ("U","Ég veit það ekki. Ég þarf að finna íbúð.","I don't know. I need to find a flat."),
  ("A","Vinkona mín leigir út íbúð í Vesturbænum. Ég skal tala við hana.","A friend of mine rents out a flat in Vesturbær. I'll talk to her."),
  ("U","Í alvöru? Takk, Gunna!","Really? Thanks, Gunna!"),
 ],
 tips=[
  ("Plans: ætla að + a verb. Ég ætla að læra = I'm going to learn.", ["Ég ætla að vera lengur.", "Ég ætla að læra íslensku."]),
  ("“Ég skal…” is a promise: I'll do it (for you).", ["Ég skal tala við hana."]),
 ],
 build=[("Ég ætla að vera lengur.","I'm going to stay longer."),("Ég þarf að finna íbúð.","I need to find a flat."),("Ég ætla að læra íslensku.","I'm going to learn Icelandic.")],
))

MORE.append(dict(
 id="ibud", is_title="Að skoða íbúð", en_title="Viewing a flat", pic="🔑",
 npc=dict(role="Lilja", en="Lilja, Gunna's friend", g="f"),
 setting="Gunna's friend Lilja shows you a small flat in Vesturbær, near the sea.",
 words=[("eldhús","kitchen","🍳"),("stofa","living room","🛋️"),("svefnherbergi","bedroom","🛏️"),("leiga","rent","💶"),("þvottavél","washing machine","🧺"),("kjallari","basement","⬇️"),("hiti","heating","♨️"),("rafmagn","electricity","⚡")],
 dialogue=[
  ("A","Komdu inn! Hér er stofan og eldhúsið.","Come in! Here's the living room and the kitchen."),
  ("U","Hvað er íbúðin stór?","How big is the flat?"),
  ("A","Sextíu fermetrar. Eitt svefnherbergi.","Sixty square metres. One bedroom."),
  ("U","Hvað kostar leigan á mánuði?","How much is the rent per month?"),
  ("A","Tvö hundruð og fimmtíu þúsund. Hiti og rafmagn eru innifalin.","Two hundred and fifty thousand. Heating and electricity are included."),
  ("U","Er þvottavél hérna?","Is there a washing machine?"),
  ("A","Já, í kjallaranum. Hún er sameiginleg.","Yes, in the basement. It's shared."),
  ("U","Mér líst vel á hana. Ég tek hana!","I like it. I'll take it!"),
 ],
 tips=[
  ("“Mér líst vel á…” = I like the look of… Like “mér líkar”, the person liking goes in the dative.", ["Mér líst vel á hana.", "Mér líst vel á það."]),
  ("Per month, per day, per night: á mánuði, á dag, á nótt.", ["á mánuði", "á nótt"]),
 ],
 build=[("Hvað kostar leigan á mánuði?","How much is the rent per month?"),("Mér líst vel á hana.","I like it."),("Ég tek hana!","I'll take it!")],
))

MORE.append(dict(
 id="matarbod", is_title="Matarboð", en_title="Invited to dinner", pic="🍖",
 npc=dict(role="Gunna", en="Gunna", g="f"),
 setting="Gunna invites you to Sunday dinner with her family.",
 words=[("matarboð","dinner party","🍽️"),("gjöf","gift","🎁"),("lambalæri","leg of lamb","🍖"),("kartöflur","potatoes","🥔"),("sósa","sauce, gravy","🥣"),("skór","shoes","👞"),("að smakka","to taste","👅"),("skál","cheers","🥂")],
 dialogue=[
  ("A","Velkomin! Komdu inn. Skórnir mega vera hér.","Welcome! Come in. Your shoes can stay here."),
  ("U","Takk fyrir boðið. Ég kom með smá gjöf.","Thanks for the invitation. I brought a little gift."),
  ("A","Æ, takk! Þetta var óþarfi.","Oh, thank you! You didn't need to."),
  ("A","Gjörðu svo vel, fáðu þér lambalæri.","Go ahead, help yourself to the lamb."),
  ("U","Mmm, þetta er rosalega gott!","Mmm, this is really good!"),
  ("A","Viltu meiri sósu?","Would you like more gravy?"),
  ("U","Já, takk! Þetta er besta lambakjöt sem ég hef smakkað.","Yes, please! This is the best lamb I've ever tasted."),
  ("A","Skál!","Cheers!"),
  ("U","Skál! Takk fyrir mig.","Cheers! Thanks for having me."),
 ],
 tips=[
  ("“Takk fyrir mig” (lit. thanks for me) is what you say after a meal or a visit.", ["Takk fyrir mig."]),
  ("“Fáðu þér…” = help yourself to… (lit. get yourself…). And shoes come off at the door.", ["Fáðu þér kaffi.", "Skórnir mega vera hér."]),
 ],
 build=[("Takk fyrir boðið.","Thanks for the invitation."),("Þetta er rosalega gott!","This is really good!"),("Takk fyrir mig.","Thanks for having me.")],
))

MORE.append(dict(
 id="simtal", is_title="Að panta tíma", en_title="Booking an appointment", pic="📞",
 npc=dict(role="Móttaka", en="Health centre reception", g="f"),
 setting="You've had a cough for a week. You phone the local health centre.",
 words=[("heilsugæsla","health centre","🏥"),("læknir","doctor","🩺"),("tími","appointment, time","🕑"),("sími","phone","📞"),("kennitala","ID number","🔢"),("á morgun","tomorrow","⏩"),("klukkan","o'clock","🕑"),("að henta","to suit","👌")],
 dialogue=[
  ("A","Heilsugæslan, góðan dag.","Health centre, good day."),
  ("U","Góðan dag. Ég vil panta tíma hjá lækni.","Good day. I'd like to book an appointment with a doctor."),
  ("A","Hver er kennitalan þín?","What's your ID number?"),
  ("U","Ég er ekki með kennitölu enn.","I don't have an ID number yet."),
  ("A","Allt í lagi. Hvað heitirðu?","All right. What's your name?"),
  ("U","Ég heiti Sam Smith.","My name is Sam Smith."),
  ("A","Geturðu komið á morgun klukkan tvö?","Can you come tomorrow at two?"),
  ("U","Já, það hentar vel.","Yes, that suits me fine."),
  ("A","Fínt. Sjáumst þá.","Good. See you then."),
 ],
 tips=[
  ("The kennitala, your Icelandic ID number, is used for almost everything: doctors, banks, phone plans.", ["Hver er kennitalan þín?"]),
  ("Times: klukkan tvö = two o'clock. Half past two is “hálf þrjú” (lit. half three!).", ["klukkan tvö", "hálf þrjú"]),
 ],
 build=[("Ég vil panta tíma hjá lækni.","I'd like to book a doctor's appointment."),("Ég er ekki með kennitölu enn.","I don't have an ID number yet."),("Það hentar vel.","That suits me fine.")],
))

MORE.append(dict(
 id="jol", is_title="Gleðileg jól", en_title="Christmas Eve", pic="🎄",
 npc=dict(role="Gunna", en="Gunna", g="f"),
 setting="Six o'clock on 24 December. The church bells ring and Christmas begins at Gunna's.",
 words=[("jól","Christmas","🎄"),("aðfangadagur","Christmas Eve","🕕"),("pakki","present (parcel)","🎁"),("jólatré","Christmas tree","🎄"),("kerti","candle","🕯️"),("möndlugrautur","rice pudding with an almond","🍚"),("mandla","almond","🌰"),("bók","book","📖")],
 dialogue=[
  ("A","Gleðileg jól! Klukkan er sex, jólin eru komin.","Merry Christmas! It's six o'clock, Christmas is here."),
  ("U","Gleðileg jól! Takk fyrir að bjóða mér.","Merry Christmas! Thanks for inviting me."),
  ("A","Fáðu þér möndlugraut. Sá sem fær möndluna fær gjöf.","Have some rice pudding. Whoever gets the almond gets a present."),
  ("U","Ég fékk möndluna!","I got the almond!"),
  ("A","Til hamingju! Og hér er pakki frá okkur.","Congratulations! And here's a present from us."),
  ("U","Bók! Ég á að lesa hana í kvöld, er það ekki?","A book! I'm supposed to read it tonight, aren't I?"),
  ("A","Jú, með súkkulaði uppi í rúmi. Það er hefð.","Yes, with chocolate, in bed. It's tradition."),
 ],
 tips=[
  ("Christmas starts at six in the evening on 24 December (aðfangadagur), when the bells ring.", ["Gleðileg jól!"]),
  ("Books are the classic gift. The pre-Christmas wave of new books is the jólabókaflóð, the Christmas book flood.", ["jólabókaflóð"]),
 ],
 build=[("Gleðileg jól!","Merry Christmas!"),("Takk fyrir að bjóða mér.","Thanks for inviting me."),("Ég fékk möndluna!","I got the almond!")],
))

MORE.append(dict(
 id="thorrablot", is_title="Þorrablót", en_title="The midwinter feast", pic="🦈",
 npc=dict(role="Ari", en="Ari", g="m"),
 setting="February. Ari takes you to a þorrablót, the midwinter feast of old preserved foods.",
 words=[("þorramatur","midwinter food","🍱"),("hákarl","fermented shark","🦈"),("svið","singed sheep's head","🐑"),("harðfiskur","dried fish","🐟"),("brennivín","Icelandic schnapps","🥃"),("sterkur","strong","💪"),("að smakka","to taste","👅"),("í staðinn","instead","🔄")],
 dialogue=[
  ("A","Velkomin á þorrablót! Viltu smakka hákarl?","Welcome to the þorrablót! Want to taste the shark?"),
  ("U","Hmm… Er hann góður?","Hmm… Is it good?"),
  ("A","Nei, en þú verður að smakka hann einu sinni.","No, but you have to taste it once."),
  ("U","Allt í lagi… Úff! Hann er mjög sterkur!","All right… Ugh! It's very strong!"),
  ("A","Ha ha! Drekktu smá brennivín með.","Ha ha! Drink a little brennivín with it."),
  ("U","Og hvað er þetta?","And what's this?"),
  ("A","Svið. Byrjaðu á kinninni.","Sheep's head. Start with the cheek."),
  ("U","Ég held að ég fái mér harðfisk í staðinn.","I think I'll have dried fish instead."),
 ],
 tips=[
  ("Þorrablót is the midwinter feast (late January to February) with old preserved foods: hákarl, svið, súrmatur.", ["þorrablót", "hákarl"]),
  ("“Þú verður að…” = you have to…", ["Þú verður að smakka hann."]),
 ],
 build=[("Viltu smakka hákarl?","Do you want to taste the shark?"),("Hann er mjög sterkur!","It's very strong!"),("Ég held að ég fái mér harðfisk.","I think I'll have dried fish.")],
))

# Recurring characters in the existing scenes (shown as the other person's name)
CAST = {"ruta": "Jón, the bus driver", "hotel": "Gunna, at the hotel", "kaffi": "Helga, at the café"}

CHAPTERS = [
 dict(id="ferd", is_title="Áður en þú ferð", en_title="Before you go", place="At home",
      scenes=["hallo", "takk", "skil", "spurn", "tolur", "med"]),
 dict(id="komin", is_title="Komin til Íslands", en_title="Arrival", place="Keflavík",
      scenes=["komur", "vegabref", "tollur", "ruta", "hotel", "um_mig"]),
 dict(id="rvk", is_title="Reykjavík", en_title="Reykjavík days", place="Reykjavík",
      scenes=["leid", "kaffi", "bakari", "bud", "sund", "veitingastadur", "spjall"]),
 dict(id="hringur", is_title="Hringvegurinn", en_title="The Ring Road", place="Vík",
      scenes=["bilaleiga", "bensin", "lokad", "gistiheimili", "ganga", "apotek"]),
 dict(id="saga", is_title="Að segja frá", en_title="Telling the story", place="Reykjavík",
      scenes=["postkort", "hvad_gerdir", "plon"]),
 dict(id="heima", is_title="Að búa á Íslandi", en_title="Living there", place="Vesturbær",
      scenes=["ibud", "matarbod", "simtal", "jol", "thorrablot"]),
]

# The grammar idea each scene is built around
FOCUS = {
 "hallo": ("Ég heiti… / Ég er…", "Saying who you are. Stress is always on the first syllable."),
 "takk": ("Já, nei, takk", "The three words you'll use most, and the breath before -kk."),
 "skil": ("ekki comes after the verb", "Ég skil → Ég skil ekki. “Not” goes straight after the verb."),
 "spurn": ("hv- questions", "Question word first, verb second: Hvar er…? Hvað kostar…?"),
 "tolur": ("1 to 4 have genders", "einn, ein, eitt: the numbers one to four change to match the thing counted."),
 "med": ("-inn, -in, -ið = “the”", "Icelandic glues “the” onto the end of the noun."),
 "komur": ("Commands: farðu!", "Telling one person what to do: farðu, komdu, sjáðu."),
 "vegabref": ("í + accusative = for how long", "Í eina viku = for one week."),
 "tollur": ("Má ég…? Ertu með…?", "Asking permission, and asking what someone has."),
 "ruta": ("til + genitive", "Going to a place: til Reykjavíkur. til always takes the genitive."),
 "hotel": ("jú vs já", "Jú is the yes for answering a negative question."),
 "um_mig": ("frá + dative", "Where you're from: frá Íslandi, frá Bandaríkjunum."),
 "leid": ("he, she, it by gender", "Every noun is masculine, feminine or neuter, and the pronoun follows."),
 "kaffi": ("The accusative: what you order", "Ég ætla að fá kaffi. The thing you get is the object, in the accusative."),
 "bakari": ("Counting what you order", "tvo snúða, tvær kleinur, tvö brauð: numbers in the accusative."),
 "bud": ("Where things are: the dative", "í + dative and á + dative say where something is."),
 "sund": ("Adjectives after “the”", "heitur pottur but heiti potturinn: adjectives go weak after “the”."),
 "veitingastadur": ("Gæti ég fengið…?", "The polite way to ask for something. The thing goes in the accusative."),
 "spjall": ("Mér líkar… (the liker in the dative)", "Some verbs put the person in the dative: mér líkar, mér finnst."),
 "bilaleiga": ("Adjectives agree in case", "sjálfskiptur bíll → sjálfskiptan bíl."),
 "bensin": ("Everyday imperatives", "Farðu varlega! Commands you'll hear on the road."),
 "lokad": ("Closed, open: gender agreement", "lokaður, lokuð, lokað follow the noun's gender."),
 "gistiheimili": ("eiga: to own, to have", "Áttu laust herbergi? Do you have a free room?"),
 "ganga": ("Talking to a group (þið)", "farðu → farið, sjáðu → sjáið."),
 "apotek": ("Ég er með… for aches", "Ég er með hausverk = I have a headache."),
 "postkort": ("The past tense", "borðaði, keypti (regular) and fór, sá (vowel change)."),
 "hvad_gerdir": ("Asking about the past", "Hvað gerðirðu? Fórstu? Hvernig var?"),
 "plon": ("ætla að = going to", "Plans for the future: Ég ætla að vera lengur."),
 "ibud": ("Mér líst vel á…", "Another dative-person verb: I like the look of it."),
 "matarbod": ("Fáðu þér… / Takk fyrir mig", "Guest phrases for an Icelandic home."),
 "simtal": ("Telling the time", "klukkan tvö, hálf þrjú."),
 "jol": ("fá → fékk, eiga að", "Ég fékk möndluna. Ég á að lesa = I'm supposed to read."),
 "thorrablot": ("verða að = have to", "Þú verður að smakka hann."),
}

# First-launch choice: which chapter order suits why you're learning
PATHS = [
 dict(id="visit", en="Visiting soon", note="Survival first: the trip, then everything else.", chapters=["ferd", "komin", "rvk", "hringur", "saga", "heima"]),
 dict(id="move", en="Moving there", note="Arrival, then everyday life sooner.", chapters=["ferd", "komin", "rvk", "saga", "heima", "hringur"]),
 dict(id="roots", en="Family roots", note="About you, family and traditions sooner.", chapters=["ferd", "komin", "saga", "heima", "rvk", "hringur"]),
 dict(id="love", en="I just love the language", note="The whole story in order.", chapters=["ferd", "komin", "rvk", "hringur", "saga", "heima"]),
]

# Sounds: a short explanation, example words, and near-identical pairs to tell apart
SOUNDS = [
 dict(id="stress", is_title="Áhersla", en_title="Stress the first syllable",
      en="Icelandic always stresses the first syllable of a word, even long names.",
      ex=["Reykjavík", "Ísland", "takk fyrir"], pairs=[]),
 dict(id="breath", is_title="kk, tt, pp", en_title="The breath before kk, tt, pp",
      en="Before kk, tt and pp there's a little h-sound: takk sounds like “tahk”. Without it, it's a different word.",
      ex=["takk", "hattur", "uppi"], pairs=[("hattur", "hat", "hatur", "hate"), ("takk", "thanks", "tak", "grip")]),
 dict(id="ll", is_title="ll og nn", en_title="ll like “tl”",
      en="Double l is said “tl”: fjall sounds like “fyatl”. After an accented vowel or ei, nn is said “tn”: steinn.",
      ex=["fjall", "Halla", "steinn"], pairs=[("fella", "to fell", "fela", "to hide")]),
 dict(id="th", is_title="þ og ð", en_title="þ and ð",
      en="þ is the th in “thin”. ð is the th in “this”, and never starts a word.",
      ex=["þú", "þak", "góður", "maður"], pairs=[("þak", "roof", "tak", "grip")]),
 dict(id="hv", is_title="hv", en_title="hv sounds like “kv”",
      en="Every hv- question word starts with a “kv” sound: hvar sounds like “kvar”.",
      ex=["hvar", "hvað", "hvenær"], pairs=[]),
 dict(id="whisper", is_title="hl, hr, hn", en_title="Whispered l, r and n",
      en="After h, the l, r or n is breathy, almost whispered.",
      ex=["hlaupa", "hratt", "hnífur"], pairs=[]),
 dict(id="accents", is_title="á, í, ú…", en_title="Accents change the vowel",
      en="An accent isn't stress, it's a different vowel: a is “a”, á is “ow”; i is “ih”, í is “ee”.",
      ex=["vín", "lág", "hús"], pairs=[("vin", "friend", "vín", "wine"), ("lag", "song", "lág", "low")]),
 dict(id="diph", is_title="au, ei, æ, ö", en_title="au, ei, æ and ö",
      en="au is like French “œil”, ei like “ay”, æ like “eye”, ö like the u in “fur”.",
      ex=["laug", "nei", "sæll", "sjö"], pairs=[]),
 dict(id="r", is_title="r", en_title="The rolled r",
      en="The r is rolled or tapped with the tip of the tongue, like Scottish or Spanish r.",
      ex=["rigning", "Reykjavík", "rúta"], pairs=[]),
]

# The 13 Yule Lads, one arriving each night from 12 December
YULE = [
 dict(day=12, name="Stekkjarstaur", en="Sheep-Cote Clod", lines=[("Stekkjarstaur kemur fyrstur.","Sheep-Cote Clod comes first."),("Hann er með stífa fætur og elskar kindamjólk.","He has stiff legs and loves sheep's milk.")]),
 dict(day=13, name="Giljagaur", en="Gully Gawk", lines=[("Giljagaur felur sig í fjósinu.","Gully Gawk hides in the cowshed."),("Hann stelur froðunni af mjólkinni.","He steals the foam off the milk.")]),
 dict(day=14, name="Stúfur", en="Stubby", lines=[("Stúfur er mjög lítill.","Stubby is very small."),("Hann stelur pönnum og borðar skófirnar.","He steals pans and eats the burnt bits.")]),
 dict(day=15, name="Þvörusleikir", en="Spoon-Licker", lines=[("Þvörusleikir er mjög mjór.","Spoon-Licker is very thin."),("Hann sleikir þvöruna þegar enginn sér.","He licks the wooden spoon when nobody's looking.")]),
 dict(day=16, name="Pottaskefill", en="Pot-Scraper", lines=[("Pottaskefill elskar afganga.","Pot-Scraper loves leftovers."),("Hann skefur innan úr pottunum.","He scrapes out the inside of the pots.")]),
 dict(day=17, name="Askasleikir", en="Bowl-Licker", lines=[("Askasleikir felur sig undir rúminu.","Bowl-Licker hides under the bed."),("Hann sleikir askana.","He licks the bowls.")]),
 dict(day=18, name="Hurðaskellir", en="Door-Slammer", lines=[("Hurðaskellir er mjög hávær.","Door-Slammer is very loud."),("Hann skellir hurðum alla nóttina.","He slams doors all night long.")]),
 dict(day=19, name="Skyrgámur", en="Skyr-Gobbler", lines=[("Skyrgámur elskar skyr.","Skyr-Gobbler loves skyr."),("Hann borðar allt skyrið í búrinu.","He eats all the skyr in the pantry.")]),
 dict(day=20, name="Bjúgnakrækir", en="Sausage-Swiper", lines=[("Bjúgnakrækir situr uppi í loftinu.","Sausage-Swiper sits up in the rafters."),("Hann stelur bjúgum.","He steals sausages.")]),
 dict(day=21, name="Gluggagægir", en="Window-Peeper", lines=[("Gluggagægir kíkir inn um gluggana.","Window-Peeper peeks in through the windows."),("Hann vill stela leikföngum.","He wants to steal toys.")]),
 dict(day=22, name="Gáttaþefur", en="Doorway-Sniffer", lines=[("Gáttaþefur er með risastórt nef.","Doorway-Sniffer has a huge nose."),("Hann finnur lyktina af laufabrauði.","He smells the leaf bread.")]),
 dict(day=23, name="Ketkrókur", en="Meat-Hook", lines=[("Ketkrókur kemur á Þorláksmessu.","Meat-Hook comes on 23 December."),("Hann notar krók til að stela kjöti.","He uses a hook to steal meat.")]),
 dict(day=24, name="Kertasníkir", en="Candle-Beggar", lines=[("Kertasníkir kemur síðastur, á aðfangadag.","Candle-Beggar comes last, on Christmas Eve."),("Hann elskar kerti.","He loves candles.")]),
]


def extra_texts():
    """Icelandic outside the scenes that needs audio and word tagging."""
    t = []
    for s in SOUNDS:
        t += s["ex"]
        for a, _, b, _ in s["pairs"]:
            t += [a, b]
    for y in YULE:
        t.append(y["name"])
        t += [a for a, _ in y["lines"]]
    return t


def extra_json():
    return {
        "chapters": CHAPTERS,
        "paths": PATHS,
        "sounds": [dict(s, pairs=[{"a": a, "a_en": ae, "b": b, "b_en": be} for a, ae, b, be in s["pairs"]]) for s in SOUNDS],
        "yule": [dict(y, lines=[{"is": a, "en": b} for a, b in y["lines"]]) for y in YULE],
    }
