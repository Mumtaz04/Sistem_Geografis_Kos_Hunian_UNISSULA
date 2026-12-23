<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\PublicKosResource;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class KosController extends Controller
{
    public function index(Request $request)
    {
        $query = DB::table('vw_kos_publik');

        if ($request->filled('jenis')) {
            $query->where('jenis_hunian', $request->jenis);
        }
        if ($request->filled('max_harga')) {
            $query->where('harga_per_bulan', '<=', (int) $request->max_harga);
        }

        $data = $query->orderBy('jarak_kampus_m')->get();

        return response()->json([
            'type' => 'FeatureCollection',
            'features' => PublicKosResource::collection($data)->resolve(),
        ]);
    }

    public function nearBrt(Request $request)
    {
        $radius = (int) $request->get('radius', 300);

        $data = DB::table('kos_hunian as k')
            ->leftJoin('batas_kelurahan as kel', 'k.id_kelurahan', '=', 'kel.id_kelurahan')
            ->join('halte_brt as h', function ($join) use ($radius) {
                $join->on(DB::raw('ST_DWithin(k.geom, h.geom, ' . $radius . ')'), '=', DB::raw('true'));
            })
            ->select([
                'k.id_kos',
                'k.nama_kos',
                'k.jenis_hunian',
                'k.harga_per_bulan',
                'k.jumlah_kamar',
                'k.kamar_tersedia',
                'k.fasilitas_utama',
                'k.jarak_kampus_m',
                'k.foto_url',
                'kel.nama_kelurahan',
                'h.nama_halte as halte_terdekat',
                DB::raw('ROUND(ST_Distance(k.geom, h.geom)::NUMERIC, 2) as jarak_halte_terdekat_m'),
                DB::raw('ST_AsGeoJSON(ST_Transform(k.geom, 4326))::json as geometry'),
            ])
            ->distinct('k.id_kos')
            ->orderBy('k.id_kos')
            ->get();

        return response()->json([
            'type' => 'FeatureCollection',
            'filter_radius_m' => $radius,
            'features' => PublicKosResource::collection($data)->resolve(),
        ]);
    }
}