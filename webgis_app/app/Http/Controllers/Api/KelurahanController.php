<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Support\Facades\DB;

class KelurahanController extends Controller
{
    public function index()
    {
        $rows = DB::table('batas_kelurahan')
            ->select([
                'id_kelurahan',
                'kode_bps',
                'nama_kelurahan',
                'kecamatan',
                'kota',
                'jumlah_penduduk',
                'luas_ha',
                DB::raw('ST_AsGeoJSON(ST_Transform(geom, 4326)) as geometry'),
            ])->get();

        $features = $rows->map(fn ($k) => [
            'type' => 'Feature',
            'geometry' => json_decode($k->geometry, true),
            'properties' => [
                'id_kelurahan' => $k->id_kelurahan,
                'kode_bps' => $k->kode_bps,
                'nama_kelurahan' => $k->nama_kelurahan,
                'kecamatan' => $k->kecamatan,
                'kota' => $k->kota,
                'jumlah_penduduk' => $k->jumlah_penduduk,
                'luas_ha' => $k->luas_ha,
            ],
        ]);

        return response()->json([
            'type' => 'FeatureCollection',
            'features' => $features,
        ]);
    }
}