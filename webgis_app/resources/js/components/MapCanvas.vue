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

              <!-- 1A. Kolom Cari Nama Kos (Autocomplete / Searchable Input) -->
              <div class="relative">
                <label class="block text-xs font-medium text-slate-600 mb-1">Cari Nama Kos</label>
                <div class="relative">
                  <input
                    v-model="searchQuery"
                    @focus="showAutocomplete = true"
                    @input="showAutocomplete = true"
                    @blur="handleAutocompleteBlur"
                    type="text"
                    placeholder="Ketik nama kos atau asrama..."
                    class="w-full text-xs border border-slate-300 rounded px-3 py-2 pr-7 focus:outline-none focus:ring-2 focus:ring-blue-500"
                  />
                  <button
                    v-if="searchQuery"
                    type="button"
                    @click="searchQuery = ''; showAutocomplete = false"
                    class="absolute right-2 top-1/2 -translate-y-1/2 text-slate-400 hover:text-slate-600 cursor-pointer"
                    title="Bersihkan pencarian"
                  >
                    <i class="fas fa-times text-[11px]"></i>
                  </button>
                </div>

                <!-- Dropdown Autocomplete Saran Kos -->
                <div
                  v-if="showAutocomplete && autocompleteSuggestions.length > 0"
                  class="absolute left-0 right-0 mt-1 bg-white border border-slate-200 rounded-md shadow-lg z-50 max-h-52 overflow-y-auto divide-y divide-slate-100"
                >
                  <button
                    v-for="item in autocompleteSuggestions"
                    :key="`ac-${item.properties.id_kos || item.properties.nama_kos}`"
                    type="button"
                    @mousedown.prevent="selectKosSuggestion(item)"
                    class="w-full text-left px-3 py-2 hover:bg-blue-50 transition cursor-pointer flex items-center justify-between gap-2"
                  >
                    <div class="min-w-0">
                      <div class="text-xs font-semibold text-slate-800 truncate">{{ item.properties.nama_kos }}</div>
                      <div class="text-[10px] text-slate-500 truncate">
                        Kel. {{ item.properties.nama_kelurahan ?? '-' }} &bull; Rp {{ Number(item.properties.harga_per_bulan || 0).toLocaleString('id-ID') }}/bln
                      </div>
                    </div>
                    <span
                      :class="getKategoriBadge(item.properties.jenis_hunian).badgeClass"
                      class="text-[10px] font-semibold px-1.5 py-0.5 rounded shrink-0"
                    >
                      {{ getKategoriBadge(item.properties.jenis_hunian).label }}
                    </span>
                  </button>
                </div>
              </div>

              <!-- 1B. Kolom Pilih Kelurahan (Dropdown dengan Auto-Zoom Batas Kelurahan) -->
              <div>
                <label class="block text-xs font-medium text-slate-600 mb-1">Pilih Kelurahan</label>
                <select
                  v-model="selectedKelurahan"
                  @change="onKelurahanChange"
                  class="w-full text-xs border border-slate-300 rounded px-3 py-2 bg-white focus:outline-none focus:ring-2 focus:ring-blue-500 cursor-pointer"
                >
                  <option value="">Semua Kelurahan</option>
                  <option v-for="kel in kelurahanOptions" :key="kel" :value="kel">
                    Kel. {{ kel }}
                  </option>
                </select>
              </div>

              <!-- Filter Radius BRT & Tombol Reset Semua Kos -->
              <div class="space-y-2 pt-1">
                <label class="block text-xs font-medium text-slate-600">Akses Halte BRT</label>
                <button
                  type="button"
                  @click="toggleNearBrt"
                  :class="onlyNearBrt ? 'bg-emerald-600 text-white border-emerald-600' : 'bg-slate-100 text-slate-700 hover:bg-slate-200 border-slate-200'"
                  class="w-full text-xs font-semibold px-3 py-2 rounded border transition cursor-pointer flex items-center justify-center gap-2"
                >
                  <i class="fas fa-bus"></i>
                  <span>{{ onlyNearBrt ? 'Filter Aktif: Kos ≤ 300m Halte BRT' : 'Filter: Kos ≤ 300m Halte BRT' }}</span>
                </button>
                <button
                  type="button"
                  @click="resetAllFilters"
                  class="w-full bg-blue-600 hover:bg-blue-700 text-white text-xs font-semibold px-3 py-2 rounded transition cursor-pointer flex items-center justify-center gap-2"
                >
                  <i class="fas fa-sync-alt"></i>
                  <span>Tampilkan Semua Kos</span>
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
            <div class="p-3 max-h-[380px] overflow-y-auto space-y-2.5 bg-slate-50/70">
              <div v-if="filteredKosList.length === 0" class="text-xs text-slate-400 text-center py-6">
                Tidak ada data kos yang sesuai filter.
              </div>
              <button
                v-for="item in filteredKosList"
                :key="item.properties.id_kos || item.properties.nama_kos"
                @click="focusKos(item)"
                :class="getKategoriBadge(item.properties.jenis_hunian).borderClass"
                class="w-full text-left p-2.5 bg-white border border-slate-200 border-l-4 rounded-md shadow-xs hover:bg-blue-50/60 hover:shadow-sm transition cursor-pointer block"
              >
                <div class="flex items-start justify-between gap-2">
                  <div class="font-semibold text-xs text-slate-800 leading-snug">{{ item.properties.nama_kos }}</div>
                  <span
                    :class="getKategoriBadge(item.properties.jenis_hunian).badgeClass"
                    class="text-[10px] font-semibold px-2 py-0.5 rounded-full shrink-0"
                  >
                    {{ getKategoriBadge(item.properties.jenis_hunian).label }}
                  </span>
                </div>
                <div class="text-[11px] text-slate-600 mt-1">
                  <span class="font-semibold text-slate-800">Rp {{ Number(item.properties.harga_per_bulan || 0).toLocaleString('id-ID') }}</span>/bln &bull;
                  {{ item.properties.kamar_tersedia }}/{{ item.properties.jumlah_kamar }} kamar tersedia
                </div>
                <div class="text-[11px] text-slate-500 mt-1 flex flex-wrap items-center gap-x-2 gap-y-0.5">
                  <span><i class="fas fa-map-marker-alt text-blue-500"></i> {{ item.properties.jarak_kampus_m }} m ke kampus</span>
                  <span>&bull; Kel. {{ item.properties.nama_kelurahan ?? '-' }}</span>
                </div>
                <div class="text-[10px] text-slate-400 mt-0.5 truncate">
                  <i class="fas fa-bus text-amber-500"></i> Halte: {{ item.properties.halte_terdekat ?? '-' }}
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

// Kalibrasi koordinat Jl. Raya Kaligawe / Jl. Raya Semarang-Demak (tanpa waypoint masuk jalan kampus)
const CALIBRATED_RUTE_COORDS = {
  'Koridor 2': [
    { lat: -6.957550, lng: 110.448000 },
    { lat: -6.956300, lng: 110.463650 },
  ],
};

const CALIBRATED_HALTE_COORDS = {
  'Halte Gerbang Utama UNISSULA': { lat: -6.956750, lng: 110.459150 },
  'Halte RSI Sultan Agung': { lat: -6.956950, lng: 110.456800 },
};

let map = null;
let gmapsRef = null;
let infoWindow = null;
let directionsService = null;
let kosDirectionsRenderer = null;
let kosLayer = null;
let kelLayer = null;
// let ruteLayer = null; // Kode sebelumnya disimpan di _backup_before_road_snap/MapCanvas.before_road_snap.vue
// let halteLayer = null; // Kode sebelumnya disimpan di _backup_before_halte_snap/MapCanvas.before_halte_snap.vue
let myLocMarker = null;
let myLocPos = null;
let pendingRouteTarget = null;
const bufferCircles = [];
const rutePolylines = [];
const ruteEntries = [];
const halteMarkers = [];

const onlyNearBrt = ref(false);
const searchQuery = ref('');
const showAutocomplete = ref(false);
const selectedKelurahan = ref('');
const selectedJenis = ref('all');
const kosFeatures = ref([]);
const kelurahanOptions = ref([]);
const totalHalte = ref(0);
const locationStatus = ref('');
const locationStatusClass = ref('text-slate-500');
const activeKosRouteInfo = ref('');
const kelurahanBoundsMap = {};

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

// Saran autocomplete berdasarkan ketikan nama kos/asrama
const autocompleteSuggestions = computed(() => {
  const q = searchQuery.value.trim().toLowerCase();
  if (!q) return [];
  return kosFeatures.value
    .filter((feature) => {
      const p = feature.properties || {};
      const kelMatch =
        !selectedKelurahan.value ||
        String(p.nama_kelurahan || '').toLowerCase() === selectedKelurahan.value.toLowerCase();
      return kelMatch && String(p.nama_kos || '').toLowerCase().includes(q);
    })
    .slice(0, 8);
});

// Sinkronisasi filter: Cari Nama Kos + Pilih Kelurahan + Kategori (Semua/Putra/Putri/Campur)
const filteredKosList = computed(() => {
  const q = searchQuery.value.trim().toLowerCase();
  return kosFeatures.value.filter((feature) => {
    const p = feature.properties || {};
    const jenisText = String(p.jenis_hunian || '').toLowerCase();
    const jenisMatch =
      selectedJenis.value === 'all' ||
      jenisText.includes(selectedJenis.value.toLowerCase());
    const kelMatch =
      !selectedKelurahan.value ||
      String(p.nama_kelurahan || '').toLowerCase() === selectedKelurahan.value.toLowerCase();
    const queryMatch =
      !q ||
      String(p.nama_kos || '').toLowerCase().includes(q);
    return jenisMatch && kelMatch && queryMatch;
  });
});

// Helper badge kategori khusus (Putra / Putri / Campur) untuk card & autocomplete
const getKategoriBadge = (jenisHunian) => {
  const raw = String(jenisHunian || '');
  const lower = raw.toLowerCase();
  if (lower.includes('putra')) {
    return { label: raw || 'Putra', badgeClass: 'bg-blue-100 text-blue-700', borderClass: 'border-l-blue-600' };
  }
  if (lower.includes('putri')) {
    return { label: raw || 'Putri', badgeClass: 'bg-rose-100 text-rose-700', borderClass: 'border-l-rose-500' };
  }
  if (lower.includes('campur')) {
    return { label: raw || 'Campur', badgeClass: 'bg-emerald-100 text-emerald-700', borderClass: 'border-l-emerald-600' };
  }
  return { label: raw || 'Hunian', badgeClass: 'bg-indigo-100 text-indigo-700', borderClass: 'border-l-indigo-600' };
};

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

const toLatLngLiteral = (pt) => ({
  lat: typeof pt.lat === 'function' ? pt.lat() : pt.lat,
  lng: typeof pt.lng === 'function' ? pt.lng() : pt.lng,
});

const projectPointToSegment = (p, a, b) => {
  const dx = b.lng - a.lng;
  const dy = b.lat - a.lat;
  if (dx === 0 && dy === 0) return a;
  const t = Math.max(0, Math.min(1, ((p.lng - a.lng) * dx + (p.lat - a.lat) * dy) / (dx * dx + dy * dy)));
  return { lat: a.lat + t * dy, lng: a.lng + t * dx };
};

const snapHalteToRuteRoad = (gmaps, rawLatLng, kodeKoridor) => {
  const koridorTokens = String(kodeKoridor || '')
    .split(',')
    .map((s) => s.trim().toLowerCase())
    .filter(Boolean);

  let candidates = ruteEntries.filter((entry) =>
    koridorTokens.includes(String(entry.kode_koridor || '').trim().toLowerCase())
  );
  if (candidates.length === 0) {
    candidates = ruteEntries;
  }
  if (candidates.length === 0 || !gmaps.geometry?.spherical) {
    return rawLatLng;
  }

  const rawObj = new gmaps.LatLng(rawLatLng.lat, rawLatLng.lng);
  let bestPoint = rawLatLng;
  let minDistance = Infinity;

  candidates.forEach((entry) => {
    const path = entry.path;
    for (let i = 0; i < path.length - 1; i += 1) {
      const a = toLatLngLiteral(path[i]);
      const b = toLatLngLiteral(path[i + 1]);
      const projected = projectPointToSegment(rawLatLng, a, b);
      const dist = gmaps.geometry.spherical.computeDistanceBetween(
        rawObj,
        new gmaps.LatLng(projected.lat, projected.lng)
      );
      if (dist < minDistance) {
        minDistance = dist;
        bestPoint = projected;
      }
    }
  });

  return bestPoint;
};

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

watch([searchQuery, selectedKelurahan, selectedJenis], () => {
  renderKosOnMap();
});

// Handler tutup dropdown autocomplete saat input kehilangan fokus
const handleAutocompleteBlur = () => {
  setTimeout(() => {
    showAutocomplete.value = false;
  }, 150);
};

// Klik salah satu saran autocomplete -> isi input, tutup saran, zoom/pan & buka popup kos
const selectKosSuggestion = (feature) => {
  searchQuery.value = feature?.properties?.nama_kos || '';
  showAutocomplete.value = false;
  focusKos(feature);
};

// Zoom/pan peta ke batas kelurahan saat dropdown kelurahan diubah
const onKelurahanChange = () => {
  if (!map) return;
  if (!selectedKelurahan.value) {
    resetMapView();
    return;
  }
  const bounds = kelurahanBoundsMap[selectedKelurahan.value];
  if (bounds) {
    map.fitBounds(bounds);
  }
};

// Reset seluruh filter (nama kos, kelurahan, kategori, dan filter radius BRT)
const resetAllFilters = async () => {
  searchQuery.value = '';
  showAutocomplete.value = false;
  selectedKelurahan.value = '';
  selectedJenis.value = 'all';
  if (onlyNearBrt.value) {
    onlyNearBrt.value = false;
    await loadKosLayer();
  } else {
    renderKosOnMap();
  }
  resetMapView();
};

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
  } else if (name === 'halte') {
    const targetMap = layersVisible.halte ? map : null;
    halteMarkers.forEach((marker) => marker.setMap(targetMap));
    // Kode sebelumnya:
    // if (halteLayer) halteLayer.setMap(layersVisible.halte ? map : null);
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

  // 1. Batas Kelurahan (Poligon) + simpan bounds tiap kelurahan untuk auto-zoom dropdown
  kelLayer = new gmaps.Data({ map });
  const kelRes = await fetch('/api/v1/kelurahan');
  const kelGeojson = await kelRes.json();
  kelLayer.addGeoJson(kelGeojson);

  // Hitung LatLngBounds & daftar nama kelurahan unik
  const kelNames = new Set();
  kelLayer.forEach((feature) => {
    const nama = getFeatureProp(feature, 'nama_kelurahan');
    if (nama) {
      kelNames.add(nama);
      const bounds = new gmaps.LatLngBounds();
      feature.getGeometry()?.forEachLatLng((latlng) => bounds.extend(latlng));
      kelurahanBoundsMap[nama] = bounds;
    }
  });
  kelurahanOptions.value = Array.from(kelNames).sort((a, b) => a.localeCompare(b, 'id'));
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
      const props = feature.properties || {};
      const calibrated = CALIBRATED_RUTE_COORDS[props.kode_koridor];
      const coordLists = calibrated ? [calibrated] : extractCoordLists(feature.geometry);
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
        ruteEntries.push({
          kode_koridor: props.kode_koridor,
          path: snappedPath,
          polyline,
        });
      }
    }
  }
  /*
   * Kode rute BRT sebelumnya (garis lurus antar titik GeoJSON):
   * ruteLayer = new gmaps.Data({ map });
   * ruteLayer.addGeoJson(ruteGeojson);
   * ruteLayer.setStyle({ strokeColor: '#7c3aed', strokeWeight: 4, strokeOpacity: 0.9 });
   */

  // 3. Halte BRT (Titik di-snap ke jalur jalan Google Maps rute BRT) & Buffer 300m
  const halteRes = await fetch('/api/v1/halte-brt');
  const halteData = await halteRes.json();

  if (Array.isArray(halteData?.features)) {
    totalHalte.value = halteData.features.length;
    halteData.features.forEach((feature) => {
      if (feature?.geometry?.type === 'Point' && Array.isArray(feature.geometry.coordinates)) {
        const [lng, lat] = feature.geometry.coordinates;
        const props = feature.properties || {};
        const basePos = CALIBRATED_HALTE_COORDS[props.nama_halte] || { lat, lng };
        const snappedPos = snapHalteToRuteRoad(gmaps, basePos, props.kode_koridor);

        const marker = new gmaps.Marker({
          position: snappedPos,
          map: layersVisible.halte ? map : null,
          title: props.nama_halte || 'Halte BRT',
          icon: {
            path: gmaps.SymbolPath.CIRCLE,
            scale: 7,
            fillColor: '#f59e0b',
            fillOpacity: 1,
            strokeColor: '#78350f',
            strokeWeight: 2,
          },
        });

        marker.addListener('click', () => {
          pendingRouteTarget = null;
          const nama = escapeHtml(props.nama_halte);
          const koridor = escapeHtml(props.kode_koridor);
          const akses = escapeHtml(props.akses_kampus);
          infoWindow.setContent(`<div style="font-size:12px;"><b>${nama}</b><br/>Koridor: ${koridor}<br/>Akses: ${akses}</div>`);
          infoWindow.setPosition(snappedPos);
          infoWindow.open(map);
        });

        halteMarkers.push(marker);

        const circle = new gmaps.Circle({
          map: layersVisible.buffer ? map : null,
          center: snappedPos,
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
  /*
   * Kode halte BRT sebelumnya (langsung pakai titik mentah dari GeoJSON):
   * halteLayer = new gmaps.Data({ map });
   * halteLayer.addGeoJson(halteData);
   * halteLayer.setStyle({
   *   icon: {
   *     path: gmaps.SymbolPath.CIRCLE,
   *     scale: 7,
   *     fillColor: '#f59e0b',
   *     fillOpacity: 1,
   *     strokeColor: '#78350f',
   *     strokeWeight: 2,
   *   },
   * });
   */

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
