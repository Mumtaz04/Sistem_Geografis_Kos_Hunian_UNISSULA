<template>
  <div class="min-h-screen flex flex-col bg-slate-100 font-sans text-slate-800">
    <!-- Top Navbar (matching htdocs blue gradient) -->
    <nav class="text-white shadow-md" style="background: linear-gradient(135deg, #007bff 0%, #0056b3 100%);">
      <div class="max-w-[1440px] mx-auto px-4 py-3 flex flex-wrap items-center justify-between gap-3">
        <div class="flex items-center gap-2.5">
          <i class="fas fa-home text-xl"></i>
          <div>
            <h1 class="text-lg font-bold leading-tight">SIG Kos &amp; Hunian Mahasiswa UNISSULA</h1>
            <p class="text-xs text-blue-100">Kecamatan Genuk, Kota Semarang (EPSG:4326 / UTM 49S)</p>
          </div>
        </div>
        <button
          @click="resetMapView"
          class="bg-white text-blue-700 hover:bg-blue-50 text-xs font-semibold px-3.5 py-2 rounded shadow-sm transition cursor-pointer flex items-center gap-1.5"
        >
          <i class="fas fa-crosshairs"></i> Pusat Kampus UNISSULA
        </button>
      </div>
    </nav>

    <!-- Main 2-Column Content -->
    <main class="flex-1 max-w-[1440px] w-full mx-auto px-4 py-5">
      <div class="grid grid-cols-1 lg:grid-cols-12 gap-5 items-start">
        <!-- Left Sidebar (4 cols) -->
        <div class="lg:col-span-4 space-y-5">
          <!-- Card 1: Pencarian & Filter Lokasi -->
          <div class="bg-white rounded-lg shadow-sm overflow-hidden border border-slate-200">
            <div class="px-4 py-3 text-white font-semibold text-sm flex items-center gap-2" style="background-color: #17a2b8;">
              <i class="fas fa-search-location"></i>
              <span>Pencarian &amp; Filter Kos</span>
            </div>
            <div class="p-4 space-y-3">
              <!-- Deteksi Lokasi Saya -->
              <div>
                <button
                  type="button"
                  @click="detectLocation"
                  class="w-full bg-emerald-600 hover:bg-emerald-700 text-white text-xs font-semibold py-2.5 px-3 rounded transition cursor-pointer flex items-center justify-center gap-2"
                >
                  <i class="fas fa-location-arrow"></i> Deteksi Lokasi Saya
                </button>
                <p v-if="locationStatus" :class="locationStatusClass" class="text-[11px] mt-1.5">
                  {{ locationStatus }}
                </p>
              </div>

              <!-- Pencarian Nama Kos -->
              <div>
                <label class="block text-xs font-medium text-slate-600 mb-1">Cari Nama Kos / Kelurahan</label>
                <input
                  v-model="searchQuery"
                  type="text"
                  placeholder="Ketik nama kos atau kelurahan..."
                  class="w-full text-xs border border-slate-300 rounded px-3 py-2 focus:outline-none focus:ring-2 focus:ring-blue-500"
                />
              </div>

              <!-- Filter Radius BRT -->
              <div>
                <label class="block text-xs font-medium text-slate-600 mb-1">Akses Halte BRT</label>
                <button
                  @click="toggleNearBrt"
                  :class="onlyNearBrt ? 'bg-emerald-600 text-white' : 'bg-slate-100 text-slate-700 hover:bg-slate-200'"
                  class="w-full text-xs font-semibold px-3 py-2 rounded border border-slate-200 transition cursor-pointer flex items-center justify-center gap-2"
                >
                  <i class="fas fa-bus"></i>
                  <span>{{ onlyNearBrt ? 'Filter Aktif: Kos ≤ 300m Halte BRT' : 'Tampilkan Semua Kos' }}</span>
                </button>
              </div>

              <!-- Info Rute ke Kos (jika aktif) -->
              <div v-if="activeKosRouteInfo" class="bg-blue-50 border-l-4 border-blue-500 p-2.5 rounded text-xs space-y-1">
                <div class="font-semibold text-blue-800 flex items-center justify-between">
                  <span><i class="fas fa-route"></i> Rute Jalan ke Kos</span>
                  <button @click="clearKosRoute" class="text-[11px] text-red-600 hover:underline cursor-pointer">Hapus</button>
                </div>
                <div class="text-slate-700">{{ activeKosRouteInfo }}</div>
              </div>
            </div>
          </div>

          <!-- Card 2: Filter Jenis Hunian & Layer Peta -->
          <div class="bg-white rounded-lg shadow-sm overflow-hidden border border-slate-200">
            <div class="px-4 py-3 text-white font-semibold text-sm flex items-center gap-2" style="background-color: #ffc107;">
              <i class="fas fa-filter"></i>
              <span>Filter Hunian &amp; Layer Peta</span>
            </div>
            <div class="p-4 space-y-3">
              <!-- Filter Jenis Hunian -->
              <div class="grid grid-cols-4 gap-1">
                <button
                  v-for="opt in jenisOptions"
                  :key="opt.value"
                  @click="selectedJenis = opt.value"
                  :class="selectedJenis === opt.value ? 'bg-blue-600 text-white border-blue-600' : 'bg-white text-blue-600 border-blue-300 hover:bg-blue-50'"
                  class="text-[11px] font-medium py-1.5 px-1 rounded border transition cursor-pointer text-center"
                >
                  {{ opt.label }}
                </button>
              </div>

              <hr class="border-slate-200" />

              <!-- Layer Peta Toggle -->
              <div class="text-xs text-slate-700 space-y-1.5">
                <div class="font-semibold text-slate-800">Layer Peta</div>
                <label class="flex items-center gap-2 cursor-pointer select-none">
                  <input type="checkbox" v-model="layersVisible.kelurahan" @change="toggleLayer('kelurahan')" class="accent-slate-600" />
                  <span>Batas Kelurahan (Poligon)</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer select-none">
                  <input type="checkbox" v-model="layersVisible.rute" @change="toggleLayer('rute')" class="accent-purple-600" />
                  <span>Rute BRT Trans Semarang (Sesuai Jalan)</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer select-none">
                  <input type="checkbox" v-model="layersVisible.halte" @change="toggleLayer('halte')" class="accent-amber-500" />
                  <span>Halte BRT (Titik)</span>
                </label>
                <label class="flex items-center gap-2 cursor-pointer select-none">
                  <input type="checkbox" v-model="layersVisible.buffer" @change="toggleLayer('buffer')" class="accent-amber-400" />
                  <span>Buffer 300m Halte BRT</span>
                </label>
              </div>
            </div>
          </div>

          <!-- Card 3: Daftar Kos & Hunian -->
          <div class="bg-white rounded-lg shadow-sm overflow-hidden border border-slate-200">
            <div class="px-4 py-3 text-white font-semibold text-sm flex items-center justify-between" style="background-color: #343a40;">
              <span class="flex items-center gap-2">
                <i class="fas fa-list"></i> Daftar Kos UNISSULA
              </span>
              <span class="bg-white text-slate-800 text-[11px] font-bold px-2 py-0.5 rounded">
                {{ filteredKosList.length }} Kos
              </span>
            </div>
            <div class="p-3 max-h-[380px] overflow-y-auto divide-y divide-slate-100">
              <div v-if="filteredKosList.length === 0" class="text-xs text-slate-400 text-center py-6">
                Tidak ada data kos yang sesuai filter.
              </div>
              <button
                v-for="item in filteredKosList"
                :key="item.properties.id_kos || item.properties.nama_kos"
                @click="focusKos(item)"
                class="w-full text-left py-2.5 px-2 hover:bg-blue-50/70 rounded transition cursor-pointer block border-l-4 border-blue-600 mb-1.5"
              >
                <div class="flex items-start justify-between gap-2">
                  <div class="font-semibold text-xs text-slate-800">{{ item.properties.nama_kos }}</div>
                  <span class="text-[10px] font-semibold px-1.5 py-0.5 rounded bg-blue-100 text-blue-700 shrink-0">
                    {{ item.properties.jenis_hunian }}
                  </span>
                </div>
                <div class="text-[11px] text-slate-500 mt-0.5">
                  Rp {{ Number(item.properties.harga_per_bulan || 0).toLocaleString('id-ID') }}/bln &bull;
                  {{ item.properties.kamar_tersedia }}/{{ item.properties.jumlah_kamar }} kamar
                </div>
                <div class="text-[11px] text-slate-400 mt-0.5">
                  <i class="fas fa-map-marker-alt text-blue-500"></i>
                  {{ item.properties.jarak_kampus_m }} m ke kampus &bull;
                  Halte: {{ item.properties.halte_terdekat ?? '-' }}
                </div>
              </button>
            </div>
          </div>
        </div>

        <!-- Right Content: Map Card + Stat Cards (8 cols) -->
        <div class="lg:col-span-8 space-y-5">
          <!-- Map Card -->
          <div class="bg-white rounded-lg shadow-sm overflow-hidden border border-slate-200">
            <div class="px-4 py-3 text-white font-semibold text-sm flex flex-wrap items-center justify-between gap-2" style="background: linear-gradient(135deg, #007bff 0%, #0056b3 100%);">
              <span class="flex items-center gap-2">
                <i class="fas fa-map-marked-alt"></i> Peta Persebaran Kos &amp; Halte BRT Sekitar UNISSULA
              </span>
              <span class="bg-white text-blue-700 text-[11px] font-bold px-2.5 py-0.5 rounded">
                {{ filteredKosList.length }} Kos Ditampilkan
              </span>
            </div>
            <div class="p-4">
              <!-- Google Maps Container (tampilan map dipertahankan) -->
              <div id="map-container" class="w-full h-[640px] rounded-[10px] shadow-md"></div>

              <!-- Legend bar below map -->
              <div class="mt-3 text-xs text-slate-600 flex flex-wrap items-center gap-x-5 gap-y-1.5">
                <span class="flex items-center gap-1.5"><i class="inline-block w-3 h-3 rounded-full bg-blue-600"></i> Kos &amp; Hunian</span>
                <span class="flex items-center gap-1.5"><i class="inline-block w-3 h-3 rounded-full bg-amber-500"></i> Halte BRT (Buffer 300m)</span>
                <span class="flex items-center gap-1.5"><i class="inline-block w-4 h-1 bg-purple-600"></i> Rute BRT Trans Semarang</span>
                <span class="flex items-center gap-1.5"><i class="inline-block w-3 h-3 border border-slate-500 bg-slate-300/40"></i> Batas Kelurahan</span>
              </div>
            </div>
          </div>

          <!-- 4 Stat Cards (matching htdocs bottom stats row) -->
          <div class="grid grid-cols-2 md:grid-cols-4 gap-4">
            <div class="rounded-lg text-white p-4 text-center shadow-sm" style="background-color: #28a745;">
              <div class="text-xs font-medium opacity-90"><i class="fas fa-building"></i> Total Kos</div>
              <div class="text-2xl font-bold mt-1">{{ kosFeatures.length }}</div>
            </div>
            <div class="rounded-lg text-white p-4 text-center shadow-sm" style="background-color: #17a2b8;">
              <div class="text-xs font-medium opacity-90"><i class="fas fa-bed"></i> Kamar Tersedia</div>
              <div class="text-2xl font-bold mt-1">{{ totalKamarTersedia }}</div>
            </div>
            <div class="rounded-lg text-white p-4 text-center shadow-sm" style="background-color: #ffc107;">
              <div class="text-xs font-medium opacity-95"><i class="fas fa-walking"></i> Tampil di Peta</div>
              <div class="text-2xl font-bold mt-1">{{ filteredKosList.length }}</div>
            </div>
            <div class="rounded-lg text-white p-4 text-center shadow-sm" style="background-color: #6c757d;">
              <div class="text-xs font-medium opacity-90"><i class="fas fa-bus-alt"></i> Halte BRT</div>
              <div class="text-2xl font-bold mt-1">{{ totalHalte }}</div>
            </div>
          </div>
        </div>
      </div>
    </main>

    <!-- Dark Footer (matching htdocs) -->
    <footer class="bg-[#343a40] text-white text-center py-3.5 px-4 mt-4 text-xs">
      <p class="m-0">&copy; 2026 Sistem Informasi Geografis Kos &amp; Hunian Mahasiswa UNISSULA</p>
    </footer>
  </div>
</template>

<script setup>
import { computed, onMounted, reactive, ref, watch } from 'vue';

const UNISSULA_CENTER = { lat: -6.9545, lng: 110.4600 };

let map = null;
let gmapsRef = null;
let infoWindow = null;
let directionsService = null;
let kosDirectionsRenderer = null;
let kosLayer = null;
let kelLayer = null;
// let ruteLayer = null; // Kode sebelumnya disimpan di _backup_before_road_snap/MapCanvas.before_road_snap.vue
let halteLayer = null;
let myLocMarker = null;
let myLocPos = null;
let pendingRouteTarget = null;
const bufferCircles = [];
const rutePolylines = [];

const onlyNearBrt = ref(false);
const searchQuery = ref('');
const selectedJenis = ref('all');
const kosFeatures = ref([]);
const totalHalte = ref(0);
const locationStatus = ref('');
const locationStatusClass = ref('text-slate-500');
const activeKosRouteInfo = ref('');

const jenisOptions = [
  { label: 'Semua', value: 'all' },
  { label: 'Putra', value: 'Putra' },
  { label: 'Putri', value: 'Putri' },
  { label: 'Campur', value: 'Campur' },
];

const layersVisible = reactive({
  kelurahan: true,
  rute: true,
  halte: true,
  buffer: true,
});

const filteredKosList = computed(() => {
  const q = searchQuery.value.trim().toLowerCase();
  return kosFeatures.value.filter((feature) => {
    const p = feature.properties || {};
    const jenisMatch =
      selectedJenis.value === 'all' ||
      String(p.jenis_hunian || '').toLowerCase() === selectedJenis.value.toLowerCase();
    const queryMatch =
      !q ||
      String(p.nama_kos || '').toLowerCase().includes(q) ||
      String(p.nama_kelurahan || '').toLowerCase().includes(q);
    return jenisMatch && queryMatch;
  });
});

const totalKamarTersedia = computed(() =>
  kosFeatures.value.reduce((sum, f) => sum + Number(f?.properties?.kamar_tersedia || 0), 0)
);

const escapeHtml = (value) => {
  if (value === null || value === undefined) return '-';
  return String(value)
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
    .replace(/'/g, '&#39;');
};

const waitForGoogleMaps = () => new Promise((resolve, reject) => {
  if (window.google?.maps) {
    resolve(window.google.maps);
    return;
  }
  let attempts = 0;
  const timer = setInterval(() => {
    attempts += 1;
    if (window.google?.maps) {
      clearInterval(timer);
      resolve(window.google.maps);
    } else if (attempts >= 50) {
      clearInterval(timer);
      reject(new Error('Google Maps API gagal dimuat.'));
    }
  }, 100);
});

const getFeatureProp = (feature, key) => feature.getProperty(key);

const buildKosInfoHtml = (props) => {
  const namaKos = escapeHtml(props.nama_kos);
  const jenisHunian = escapeHtml(props.jenis_hunian);
  const harga = Number(props.harga_per_bulan || 0).toLocaleString('id-ID');
  const kamarTersedia = escapeHtml(props.kamar_tersedia);
  const jumlahKamar = escapeHtml(props.jumlah_kamar);
  const jarakKampus = escapeHtml(props.jarak_kampus_m);
  const halteTerdekat = escapeHtml(props.halte_terdekat);
  const jarakHalte = escapeHtml(props.jarak_halte_terdekat_m);
  const namaKelurahan = escapeHtml(props.nama_kelurahan);
  const fasilitas = escapeHtml(props.fasilitas_utama);

  return `
    <div style="min-width:220px;font-size:12px;line-height:1.45;color:#1e293b;">
      <strong style="font-size:13px;color:#1e293b;">${namaKos}</strong><br/>
      <span style="background:#dbeafe;color:#1e40af;padding:1px 6px;border-radius:4px;font-size:11px;">${jenisHunian}</span>
      <hr style="margin:6px 0;border-color:#e2e8f0;"/>
      <b>Tarif:</b> Rp ${harga}/bln<br/>
      <b>Kamar:</b> ${kamarTersedia} tersedia / ${jumlahKamar} total<br/>
      <b>Jarak Kampus:</b> ${jarakKampus} m<br/>
      <b>Halte Terdekat:</b> ${halteTerdekat} (${jarakHalte} m)<br/>
      <b>Kelurahan:</b> ${namaKelurahan}<br/>
      <b>Fasilitas:</b> ${fasilitas}
      <div style="margin-top:8px;">
        <button id="btn-route-kos" type="button" style="width:100%;background:#2563eb;color:#fff;border:none;border-radius:4px;padding:5px 8px;font-size:11px;font-weight:600;cursor:pointer;">
          Tampilkan Rute Jalan ke Kos
        </button>
      </div>
    </div>
  `;
};

const routeToKos = (destLatLng, kosName) => {
  if (!directionsService || !kosDirectionsRenderer || !gmapsRef) return;
  const origin = myLocPos || UNISSULA_CENTER;
  const originLabel = myLocPos ? 'Lokasi Anda' : 'UNISSULA';

  directionsService.route(
    {
      origin,
      destination: destLatLng,
      travelMode: gmapsRef.TravelMode.DRIVING,
    },
    (res, status) => {
      if (status === 'OK' && res?.routes?.[0]) {
        kosDirectionsRenderer.setDirections(res);
        const leg = res.routes[0].legs?.[0];
        const jarak = leg?.distance?.text || '-';
        const durasi = leg?.duration?.text || '-';
        activeKosRouteInfo.value = `${originLabel} → ${kosName} (${jarak}, ${durasi})`;
      } else {
        activeKosRouteInfo.value = `Rute tidak tersedia (${status})`;
      }
    }
  );
};

const clearKosRoute = () => {
  if (kosDirectionsRenderer) {
    kosDirectionsRenderer.set('directions', null);
  }
  activeKosRouteInfo.value = '';
};

const extractCoordLists = (geometry) => {
  if (!geometry) return [];
  if (geometry.type === 'LineString' && Array.isArray(geometry.coordinates)) {
    return [geometry.coordinates.map(([lng, lat]) => ({ lat, lng }))];
  }
  if (geometry.type === 'MultiLineString' && Array.isArray(geometry.coordinates)) {
    return geometry.coordinates.map((line) => line.map(([lng, lat]) => ({ lat, lng })));
  }
  return [];
};

const snapLineToGoogleRoads = (gmaps, coords) => new Promise((resolve) => {
  if (!directionsService || coords.length < 2) {
    resolve(coords);
    return;
  }

  // Batasi maksimal 25 titik (origin + 23 waypoints + destination) sesuai batas Google Directions API
  let sampled = coords;
  if (coords.length > 25) {
    const step = (coords.length - 1) / 24;
    sampled = Array.from({ length: 25 }, (_, i) => coords[Math.round(i * step)]);
  }

  const origin = sampled[0];
  const destination = sampled[sampled.length - 1];
  const waypoints = sampled.slice(1, -1).map((pt) => ({
    location: pt,
    stopover: false,
  }));

  directionsService.route(
    {
      origin,
      destination,
      waypoints,
      travelMode: gmaps.TravelMode.DRIVING,
      optimizeWaypoints: false,
    },
    (res, status) => {
      if (status === 'OK' && res?.routes?.[0]?.overview_path) {
        resolve(res.routes[0].overview_path);
      } else {
        // Fallback ke koordinat asli jika Directions API gagal/limit
        resolve(coords);
      }
    }
  );
});

const renderKosOnMap = () => {
  if (!map || !kosLayer) return;
  kosLayer.forEach((feature) => {
    kosLayer.remove(feature);
  });
  kosLayer.addGeoJson({
    type: 'FeatureCollection',
    features: filteredKosList.value,
  });
};

const loadKosLayer = async () => {
  const url = onlyNearBrt.value ? '/api/v1/kos/near-brt?radius=300' : '/api/v1/kos';
  const res = await fetch(url);
  const geojson = await res.json();
  kosFeatures.value = Array.isArray(geojson?.features) ? geojson.features : [];
  renderKosOnMap();
};

watch([searchQuery, selectedJenis], () => {
  renderKosOnMap();
});

const toggleNearBrt = async () => {
  onlyNearBrt.value = !onlyNearBrt.value;
  await loadKosLayer();
};

const toggleLayer = (name) => {
  if (!map) return;
  if (name === 'kelurahan' && kelLayer) {
    kelLayer.setMap(layersVisible.kelurahan ? map : null);
  } else if (name === 'rute') {
    const targetMap = layersVisible.rute ? map : null;
    rutePolylines.forEach((poly) => poly.setMap(targetMap));
    // Kode sebelumnya:
    // if (ruteLayer) ruteLayer.setMap(layersVisible.rute ? map : null);
  } else if (name === 'halte' && halteLayer) {
    halteLayer.setMap(layersVisible.halte ? map : null);
  } else if (name === 'buffer') {
    const targetMap = layersVisible.buffer ? map : null;
    bufferCircles.forEach((circle) => circle.setMap(targetMap));
  }
};

const resetMapView = () => {
  if (!map) return;
  map.panTo(UNISSULA_CENTER);
  map.setZoom(15);
};

const focusKos = (feature) => {
  if (!map || !infoWindow || !feature?.geometry?.coordinates) return;
  const [lng, lat] = feature.geometry.coordinates;
  const pos = { lat, lng };
  const props = feature.properties || {};
  pendingRouteTarget = { latLng: pos, name: props.nama_kos || 'Kos' };
  map.panTo(pos);
  map.setZoom(17);
  infoWindow.setContent(buildKosInfoHtml(props));
  infoWindow.setPosition(pos);
  infoWindow.open(map);
};

const detectLocation = () => {
  if (!navigator.geolocation) {
    locationStatus.value = 'Geolocation tidak didukung browser ini.';
    locationStatusClass.value = 'text-red-600';
    return;
  }
  locationStatus.value = 'Mendeteksi lokasi Anda...';
  locationStatusClass.value = 'text-amber-600';

  navigator.geolocation.getCurrentPosition(
    (pos) => {
      const userPos = { lat: pos.coords.latitude, lng: pos.coords.longitude };
      myLocPos = userPos;
      locationStatus.value = `Lokasi terdeteksi: ${userPos.lat.toFixed(5)}, ${userPos.lng.toFixed(5)}`;
      locationStatusClass.value = 'text-emerald-600';

      if (map && gmapsRef) {
        if (myLocMarker) myLocMarker.setMap(null);
        myLocMarker = new gmapsRef.Marker({
          position: userPos,
          map,
          title: 'Lokasi Saya',
          icon: {
            path: gmapsRef.SymbolPath.CIRCLE,
            scale: 8,
            fillColor: '#10b981',
            fillOpacity: 1,
            strokeColor: '#ffffff',
            strokeWeight: 2,
          },
        });
        map.panTo(userPos);
        map.setZoom(16);
      }
    },
    (err) => {
      locationStatus.value = `Gagal mendeteksi lokasi: ${err.message}`;
      locationStatusClass.value = 'text-red-600';
    }
  );
};

onMounted(async () => {
  const gmaps = await waitForGoogleMaps();
  gmapsRef = gmaps;

  map = new gmaps.Map(document.getElementById('map-container'), {
    center: UNISSULA_CENTER,
    zoom: 15,
    mapTypeId: gmaps.MapTypeId.ROADMAP,
    mapTypeControl: true,
    mapTypeControlOptions: {
      position: gmaps.ControlPosition.TOP_LEFT,
    },
    streetViewControl: false,
    fullscreenControl: true,
  });

  infoWindow = new gmaps.InfoWindow();
  infoWindow.addListener('domready', () => {
    const btn = document.getElementById('btn-route-kos');
    if (btn && pendingRouteTarget) {
      btn.onclick = () => routeToKos(pendingRouteTarget.latLng, pendingRouteTarget.name);
    }
  });

  directionsService = new gmaps.DirectionsService();
  kosDirectionsRenderer = new gmaps.DirectionsRenderer({
    map,
    suppressMarkers: true,
    polylineOptions: {
      strokeColor: '#2563eb',
      strokeWeight: 5,
      strokeOpacity: 0.9,
    },
  });

  // 1. Batas Kelurahan (Poligon)
  kelLayer = new gmaps.Data({ map });
  const kelRes = await fetch('/api/v1/kelurahan');
  kelLayer.addGeoJson(await kelRes.json());
  kelLayer.setStyle({
    strokeColor: '#475569',
    strokeWeight: 1.5,
    fillColor: '#94a3b8',
    fillOpacity: 0.12,
  });
  kelLayer.addListener('click', (event) => {
    pendingRouteTarget = null;
    const nama = escapeHtml(getFeatureProp(event.feature, 'nama_kelurahan'));
    const luas = escapeHtml(getFeatureProp(event.feature, 'luas_ha'));
    infoWindow.setContent(`<div style="font-size:12px;">Kel. ${nama} (${luas} Ha)</div>`);
    infoWindow.setPosition(event.latLng);
    infoWindow.open(map);
  });

  // 2. Rute BRT Trans Semarang (Garis di-snap ke jalan Google Maps via DirectionsService)
  const ruteRes = await fetch('/api/v1/rute-brt');
  const ruteGeojson = await ruteRes.json();
  if (Array.isArray(ruteGeojson?.features)) {
    for (const feature of ruteGeojson.features) {
      const coordLists = extractCoordLists(feature.geometry);
      const props = feature.properties || {};
      for (const coords of coordLists) {
        const snappedPath = await snapLineToGoogleRoads(gmaps, coords);
        const polyline = new gmaps.Polyline({
          path: snappedPath,
          map: layersVisible.rute ? map : null,
          strokeColor: '#7c3aed',
          strokeWeight: 4,
          strokeOpacity: 0.9,
        });
        polyline.addListener('click', (event) => {
          pendingRouteTarget = null;
          const kode = escapeHtml(props.kode_koridor);
          const trayek = escapeHtml(props.nama_trayek);
          const tarif = escapeHtml(props.tarif_mahasiswa);
          infoWindow.setContent(`<div style="font-size:12px;"><b>${kode}</b><br/>${trayek}<br/>Tarif Mhs: Rp ${tarif}</div>`);
          infoWindow.setPosition(event.latLng);
          infoWindow.open(map);
        });
        rutePolylines.push(polyline);
      }
    }
  }
  /*
   * Kode rute BRT sebelumnya (garis lurus antar titik GeoJSON):
   * ruteLayer = new gmaps.Data({ map });
   * ruteLayer.addGeoJson(ruteGeojson);
   * ruteLayer.setStyle({ strokeColor: '#7c3aed', strokeWeight: 4, strokeOpacity: 0.9 });
   */

  // 3. Halte BRT (Titik) & Buffer 300m
  halteLayer = new gmaps.Data({ map });
  const halteRes = await fetch('/api/v1/halte-brt');
  const halteData = await halteRes.json();
  halteLayer.addGeoJson(halteData);
  halteLayer.setStyle({
    icon: {
      path: gmaps.SymbolPath.CIRCLE,
      scale: 7,
      fillColor: '#f59e0b',
      fillOpacity: 1,
      strokeColor: '#78350f',
      strokeWeight: 2,
    },
  });
  halteLayer.addListener('click', (event) => {
    pendingRouteTarget = null;
    const nama = escapeHtml(getFeatureProp(event.feature, 'nama_halte'));
    const koridor = escapeHtml(getFeatureProp(event.feature, 'kode_koridor'));
    const akses = escapeHtml(getFeatureProp(event.feature, 'akses_kampus'));
    infoWindow.setContent(`<div style="font-size:12px;"><b>${nama}</b><br/>Koridor: ${koridor}<br/>Akses: ${akses}</div>`);
    infoWindow.setPosition(event.latLng);
    infoWindow.open(map);
  });

  if (Array.isArray(halteData?.features)) {
    totalHalte.value = halteData.features.length;
    halteData.features.forEach((feature) => {
      if (feature?.geometry?.type === 'Point' && Array.isArray(feature.geometry.coordinates)) {
        const [lng, lat] = feature.geometry.coordinates;
        const circle = new gmaps.Circle({
          map,
          center: { lat, lng },
          radius: 300,
          strokeColor: '#f59e0b',
          strokeWeight: 1,
          fillColor: '#fef3c7',
          fillOpacity: 0.25,
          clickable: false,
        });
        bufferCircles.push(circle);
      }
    });
  }

  // 4. Kos & Hunian Mahasiswa (Titik)
  kosLayer = new gmaps.Data({ map });
  kosLayer.setStyle({
    icon: {
      path: gmaps.SymbolPath.CIRCLE,
      scale: 8,
      fillColor: '#2563eb',
      fillOpacity: 0.9,
      strokeColor: '#ffffff',
      strokeWeight: 2,
    },
  });
  kosLayer.addListener('click', (event) => {
    const f = event.feature;
    const props = {
      nama_kos: getFeatureProp(f, 'nama_kos'),
      jenis_hunian: getFeatureProp(f, 'jenis_hunian'),
      harga_per_bulan: getFeatureProp(f, 'harga_per_bulan'),
      kamar_tersedia: getFeatureProp(f, 'kamar_tersedia'),
      jumlah_kamar: getFeatureProp(f, 'jumlah_kamar'),
      jarak_kampus_m: getFeatureProp(f, 'jarak_kampus_m'),
      halte_terdekat: getFeatureProp(f, 'halte_terdekat'),
      jarak_halte_terdekat_m: getFeatureProp(f, 'jarak_halte_terdekat_m'),
      nama_kelurahan: getFeatureProp(f, 'nama_kelurahan'),
      fasilitas_utama: getFeatureProp(f, 'fasilitas_utama'),
    };
    pendingRouteTarget = { latLng: event.latLng, name: props.nama_kos || 'Kos' };
    infoWindow.setContent(buildKosInfoHtml(props));
    infoWindow.setPosition(event.latLng);
    infoWindow.open(map);
  });

  await loadKosLayer();
});
</script>
