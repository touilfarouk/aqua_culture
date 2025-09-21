/**
 * Client Map JavaScript - Concessions Aquacoles
 * Interface client pour visualiser et postuler aux concessions
 */

// Configuration
const API_BASE_URL = '../../backend/api';

// Variables globales
let map;
let concessions = [];
let filteredConcessions = [];
let concessionsLayer;

// Initialisation
$(document).ready(function() {
    initMap();
    loadConcessions();
    loadStatistics();
});

// Initialiser la carte
function initMap() {
    // Créer la carte centrée sur l'Algérie
    map = L.map('map').setView([28.0339, 1.6596], 6);

    // Ajouter les tuiles
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '© OpenStreetMap contributors'
    }).addTo(map);

    // Groupe pour les concessions
    concessionsLayer = L.layerGroup().addTo(map);
}

// Charger les concessions
async function loadConcessions() {
    try {
        showLoading();
        
        const response = await fetch(`${API_BASE_URL}/concessions.php/map?statut=disponible`);
        const data = await response.json();
        
        if (data.success) {
            concessions = data.data;
            filteredConcessions = [...concessions];
            displayConcessionsOnMap();
            populateWilayaFilter();
        } else {
            showAlert('danger', 'Erreur lors du chargement des concessions');
        }
        
    } catch (error) {
        console.error('Erreur:', error);
        showAlert('danger', 'Erreur de connexion au serveur');
    } finally {
        hideLoading();
    }
}

// Charger les statistiques
async function loadStatistics() {
    try {
        const response = await fetch(`${API_BASE_URL}/concessions.php/statistics`);
        const data = await response.json();
        
        if (data.success) {
            displayStatistics(data.data);
        }
        
    } catch (error) {
        console.error('Erreur statistiques:', error);
    }
}

// Afficher les statistiques
function displayStatistics(stats) {
    const disponibles = stats.par_statut?.disponible || 0;
    const superficieTerre = stats.superficie_disponible?.superficie_terre_totale || 0;
    const superficieMer = stats.superficie_disponible?.superficie_mer_totale || 0;
    const wilayas = stats.par_wilaya?.length || 0;

    const html = `
        <div class="stat-card">
            <div class="stat-number">${disponibles}</div>
            <div class="stat-label">Zones disponibles</div>
        </div>
        <div class="stat-card">
            <div class="stat-number">${Math.round(superficieTerre)}</div>
            <div class="stat-label">Hectares à terre</div>
        </div>
        <div class="stat-card">
            <div class="stat-number">${Math.round(superficieMer)}</div>
            <div class="stat-label">Hectares en mer</div>
        </div>
        <div class="stat-card">
            <div class="stat-number">${wilayas}</div>
            <div class="stat-label">Wilayas couvertes</div>
        </div>
    `;
    
    $('#stats-grid').html(html);
}

// Afficher les concessions sur la carte
function displayConcessionsOnMap() {
    // Vider le layer
    concessionsLayer.clearLayers();
    
    filteredConcessions.forEach(concession => {
        if (concession.coordonnee_a && concession.coordonnee_b && 
            concession.coordonnee_c && concession.coordonnee_d) {
            
            const coordinates = [
                parseCoordinate(concession.coordonnee_a),
                parseCoordinate(concession.coordonnee_b),
                parseCoordinate(concession.coordonnee_c),
                parseCoordinate(concession.coordonnee_d)
            ];
            
            const color = getStatusColor(concession.statut);
            
            const polygon = L.polygon(coordinates, {
                color: color,
                weight: 2,
                fillOpacity: 0.4,
                concessionId: concession.id_concession
            });
            
            // Popup avec informations et bouton de candidature
            const popupContent = createPopupContent(concession);
            polygon.bindPopup(popupContent, {
                className: 'concession-popup',
                maxWidth: 350
            });
            
            // Événements
            polygon.on('mouseover', function() {
                this.setStyle({ weight: 3, fillOpacity: 0.6 });
            });
            
            polygon.on('mouseout', function() {
                this.setStyle({ weight: 2, fillOpacity: 0.4 });
            });
            
            concessionsLayer.addLayer(polygon);
        }
    });
}

// Créer le contenu du popup
function createPopupContent(concession) {
    const superficieTotale = (parseFloat(concession.superficie_terre || 0) + 
                            parseFloat(concession.superficie_mer || 0)).toFixed(1);
    
    const typeZone = getZoneType(concession);
    
    return `
        <div class="concession-popup">
            <h6>${concession.wilaya} - ${concession.commune}</h6>
            
            <div class="mb-2">
                <i class="fas fa-map-marker-alt me-2"></i>
                <strong>Lieu:</strong> ${concession.lieu_dit || 'Non spécifié'}
            </div>
            
            <div class="mb-2">
                <i class="fas fa-expand-arrows-alt me-2"></i>
                <strong>Superficie:</strong> ${superficieTotale} ha (${typeZone})
            </div>
            
            <div class="mb-2">
                <i class="fas fa-water me-2"></i>
                <strong>Terre:</strong> ${concession.superficie_terre || 0} ha | 
                <strong>Mer:</strong> ${concession.superficie_mer || 0} ha
            </div>
            
            <div class="mb-2">
                <i class="fas fa-info-circle me-2"></i>
                <strong>Statut:</strong> 
                <span class="status-badge status-${concession.statut}">${concession.statut}</span>
            </div>
            
            ${concession.description ? `
                <div class="mb-2">
                    <i class="fas fa-file-text me-2"></i>
                    <strong>Description:</strong> ${concession.description}
                </div>
            ` : ''}
            
            <hr style="margin: 0.75rem 0;">
            
            <div class="d-grid">
                <button class="btn btn-apply" onclick="applyForConcession(${concession.id_concession})">
                    <i class="fas fa-paper-plane me-2"></i>
                    Postuler pour cette zone
                </button>
            </div>
        </div>
    `;
}

// Postuler pour une concession
function applyForConcession(concessionId) {
    // Rediriger vers le formulaire avec l'ID de la concession
    window.location.href = `application-form.html?concession=${concessionId}`;
}

// Peupler le filtre des wilayas
function populateWilayaFilter() {
    const wilayas = [...new Set(concessions.map(c => c.wilaya))].sort();
    const select = $('#wilaya-filter');
    
    wilayas.forEach(wilaya => {
        select.append(`<option value="${wilaya}">${wilaya}</option>`);
    });
}

// Appliquer les filtres
function applyFilters() {
    const wilayaFilter = $('#wilaya-filter').val();
    const superficieFilter = parseFloat($('#superficie-filter').val()) || 0;
    
    filteredConcessions = concessions.filter(concession => {
        // Filtre wilaya
        if (wilayaFilter && concession.wilaya !== wilayaFilter) {
            return false;
        }
        
        // Filtre superficie
        if (superficieFilter > 0) {
            const superficieTotale = parseFloat(concession.superficie_terre || 0) + 
                                   parseFloat(concession.superficie_mer || 0);
            if (superficieTotale < superficieFilter) {
                return false;
            }
        }
        
        return true;
    });
    
    displayConcessionsOnMap();
    showAlert('info', `${filteredConcessions.length} concession(s) trouvée(s)`);
}

// Effacer les filtres
function clearFilters() {
    $('#wilaya-filter').val('');
    $('#superficie-filter').val('');
    
    filteredConcessions = [...concessions];
    displayConcessionsOnMap();
}

// Centrer la carte sur l'Algérie
function centerMapOnAlgeria() {
    map.setView([28.0339, 1.6596], 6);
}

// Afficher ma position
function showMyLocation() {
    if (navigator.geolocation) {
        navigator.geolocation.getCurrentPosition(
            position => {
                const lat = position.coords.latitude;
                const lng = position.coords.longitude;
                
                map.setView([lat, lng], 10);
                
                L.marker([lat, lng])
                    .addTo(map)
                    .bindPopup('Votre position')
                    .openPopup();
            },
            error => {
                showAlert('warning', 'Impossible de déterminer votre position');
            }
        );
    } else {
        showAlert('warning', 'Géolocalisation non supportée par votre navigateur');
    }
}

// Fonctions utilitaires
function parseCoordinate(coordString) {
    const [lat, lng] = coordString.split(',').map(parseFloat);
    return [lat, lng];
}

function getStatusColor(statut) {
    switch (statut) {
        case 'disponible': return '#10b981';
        case 'reservee': return '#f59e0b';
        case 'occupee': return '#ef4444';
        default: return '#6b7280';
    }
}

function getZoneType(concession) {
    const terre = parseFloat(concession.superficie_terre || 0);
    const mer = parseFloat(concession.superficie_mer || 0);
    
    if (terre > 0 && mer > 0) return 'Mixte';
    if (mer > 0) return 'Marine';
    return 'Terrestre';
}

function showLoading() {
    $('#loading-overlay').removeClass('d-none');
}

function hideLoading() {
    $('#loading-overlay').addClass('d-none');
}

function showAlert(type, message) {
    const alertHtml = `
        <div class="alert alert-${type} alert-dismissible fade show" role="alert">
            <i class="fas fa-${type === 'success' ? 'check-circle' : type === 'danger' ? 'exclamation-circle' : 'info-circle'} me-2"></i>
            ${message}
            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>
        </div>
    `;
    
    $('#alert-container').html(alertHtml);
    
    setTimeout(() => {
        $('.alert').fadeOut();
    }, 5000);
}
