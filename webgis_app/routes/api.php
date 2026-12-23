<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\Api\KosController;
use App\Http\Controllers\Api\BrtController;
use App\Http\Controllers\Api\KelurahanController;

Route::prefix('v1')->group(function () {
    Route::get('/kos', [KosController::class, 'index']);
    Route::get('/kos/near-brt', [KosController::class, 'nearBrt']); // Filter radius <= 300m
    Route::get('/rute-brt', [BrtController::class, 'rute']);
    Route::get('/halte-brt', [BrtController::class, 'halte']);
    Route::get('/kelurahan', [KelurahanController::class, 'index']);
});
