/**
 * Application Form JavaScript - Demande de Concession
 * Gestion du formulaire multi-étapes pour les demandes de concession
 */

// Configuration
const API_BASE_URL = '../../backend/api';

// Variables globales
let currentStep = 1;
let totalSteps = 4;
let concessionData = null;
let uploadedFiles = [];

// Initialisation
$(document).ready(function() {
    // Récupérer l'ID de la concession depuis l'URL
    const urlParams = new URLSearchParams(window.location.search);
    const concessionId = urlParams.get('concession');
    
    if (concessionId) {
        $('#concession-id').val(concessionId);
        loadConcessionInfo(concessionId);
    } else {
        showAlert('warning', 'Aucune concession sélectionnée. Retournez à la carte pour choisir une zone.');
    }
    
    // Configurer les événements
    setupFileUpload();
});

// Charger les informations de la concession
async function loadConcessionInfo(concessionId) {
    try {
        const response = await fetch(`${API_BASE_URL}/concessions.php/${concessionId}`);
        const data = await response.json();
        
        if (data.success) {
            concessionData = data.data;
            displayConcessionInfo();
        } else {
            showAlert('danger', 'Impossible de charger les informations de la concession');
        }
        
    } catch (error) {
        console.error('Erreur:', error);
        showAlert('danger', 'Erreur de connexion au serveur');
    }
}

// Afficher les informations de la concession
function displayConcessionInfo() {
    if (!concessionData) return;
    
    const superficieTotale = (parseFloat(concessionData.superficie_terre || 0) + 
                            parseFloat(concessionData.superficie_mer || 0)).toFixed(1);
    
    const typeZone = getZoneType(concessionData);
    
    const html = `
        <h5><i class="fas fa-map-marker-alt me-2"></i>Zone sélectionnée</h5>
        <div class="row">
            <div class="col-md-6">
                <div class="info-item">
                    <span class="info-label">Localisation:</span>
                    <span class="info-value">${concessionData.wilaya} - ${concessionData.commune}</span>
                </div>
                <div class="info-item">
                    <span class="info-label">Lieu-dit:</span>
                    <span class="info-value">${concessionData.lieu_dit || 'Non spécifié'}</span>
                </div>
                <div class="info-item">
                    <span class="info-label">Type de zone:</span>
                    <span class="info-value">${typeZone}</span>
                </div>
            </div>
            <div class="col-md-6">
                <div class="info-item">
                    <span class="info-label">Superficie totale:</span>
                    <span class="info-value">${superficieTotale} hectares</span>
                </div>
                <div class="info-item">
                    <span class="info-label">Superficie terre:</span>
                    <span class="info-value">${concessionData.superficie_terre || 0} ha</span>
                </div>
                <div class="info-item">
                    <span class="info-label">Superficie mer:</span>
                    <span class="info-value">${concessionData.superficie_mer || 0} ha</span>
                </div>
            </div>
        </div>
        ${concessionData.description ? `
            <div class="info-item mt-3">
                <span class="info-label">Description:</span>
                <span class="info-value">${concessionData.description}</span>
            </div>
        ` : ''}
    `;
    
    $('#concession-info').html(html);
}

// Navigation entre les étapes
function nextStep() {
    if (validateCurrentStep()) {
        if (currentStep < totalSteps) {
            currentStep++;
            updateStepDisplay();
            
            if (currentStep === 4) {
                generateSummary();
            }
        }
    }
}

function previousStep() {
    if (currentStep > 1) {
        currentStep--;
        updateStepDisplay();
    }
}

// Mettre à jour l'affichage des étapes
function updateStepDisplay() {
    // Masquer toutes les étapes
    $('.form-step').removeClass('active');
    $('.step').removeClass('active completed');
    
    // Afficher l'étape actuelle
    $(`#step-${currentStep}`).addClass('active');
    $(`#step-indicator-${currentStep}`).addClass('active');
    
    // Marquer les étapes précédentes comme complétées
    for (let i = 1; i < currentStep; i++) {
        $(`#step-indicator-${i}`).addClass('completed');
    }
    
    // Gérer les boutons de navigation
    if (currentStep === 1) {
        $('#prev-btn').hide();
    } else {
        $('#prev-btn').show();
    }
    
    if (currentStep === totalSteps) {
        $('#next-btn').hide();
        $('#submit-btn').show();
    } else {
        $('#next-btn').show();
        $('#submit-btn').hide();
    }
}

// Valider l'étape actuelle
function validateCurrentStep() {
    let isValid = true;
    const currentStepElement = $(`#step-${currentStep}`);
    
    // Supprimer les anciennes erreurs
    currentStepElement.find('.is-invalid').removeClass('is-invalid');
    
    switch (currentStep) {
        case 1:
            // Valider le type de demandeur
            if (!$('input[name="type_demandeur"]:checked').length) {
                showAlert('warning', 'Veuillez sélectionner le type de demandeur');
                isValid = false;
                break;
            }
            
            const typeSelected = $('input[name="type_demandeur"]:checked').val();
            
            if (typeSelected === 'physique') {
                const requiredFields = ['civilite', 'nom', 'prenom', 'date_naissance', 'lieu_naissance', 'adresse', 'ville', 'telephone', 'email', 'num_identite'];
                isValid = validateRequiredFields(requiredFields);
                
                // Valider l'email
                const email = $('input[name="email"]').val();
                if (email && !isValidEmail(email)) {
                    $('input[name="email"]').addClass('is-invalid');
                    showAlert('warning', 'Veuillez saisir une adresse email valide');
                    isValid = false;
                }
            } else if (typeSelected === 'morale') {
                const requiredFields = ['raison_sociale', 'forme_juridique', 'registre_commerce', 'nif', 'adresse_siege', 'ville_siege', 'telephone_siege', 'email_siege'];
                isValid = validateRequiredFields(requiredFields);
                
                // Valider l'email
                const email = $('input[name="email_siege"]').val();
                if (email && !isValidEmail(email)) {
                    $('input[name="email_siege"]').addClass('is-invalid');
                    showAlert('warning', 'Veuillez saisir une adresse email valide');
                    isValid = false;
                }
            }
            break;
            
        case 2:
            // Valider le projet
            const projectRequiredFields = ['denomination_projet', 'type_aquaculture'];
            isValid = validateRequiredFields(projectRequiredFields);
            break;
            
        case 3:
            // Valider les documents
            if (uploadedFiles.length === 0) {
                showAlert('warning', 'Veuillez joindre au moins un document');
                isValid = false;
            }
            break;
            
        case 4:
            // Valider l'acceptation des conditions
            if (!$('#accept-terms').is(':checked')) {
                showAlert('warning', 'Veuillez accepter les conditions générales');
                isValid = false;
            }
            break;
    }
    
    return isValid;
}

// Valider les champs obligatoires
function validateRequiredFields(fields) {
    let isValid = true;
    
    fields.forEach(field => {
        const input = $(`[name="${field}"]`);
        if (!input.val() || input.val().trim() === '') {
            input.addClass('is-invalid');
            isValid = false;
        }
    });
    
    if (!isValid) {
        showAlert('warning', 'Veuillez remplir tous les champs obligatoires');
    }
    
    return isValid;
}

// Basculer entre personne physique et morale
function togglePersonType() {
    const physique = $('#physique').is(':checked');
    const morale = $('#morale').is(':checked');
    
    if (physique) {
        $('#personne-physique-fields').show();
        $('#personne-morale-fields').hide();
        setRequiredFields('#personne-physique-fields', true);
        setRequiredFields('#personne-morale-fields', false);
    } else if (morale) {
        $('#personne-physique-fields').hide();
        $('#personne-morale-fields').show();
        setRequiredFields('#personne-physique-fields', false);
        setRequiredFields('#personne-morale-fields', true);
    }
}

// Définir les champs obligatoires
function setRequiredFields(container, required) {
    const inputs = $(container).find('input, select, textarea');
    inputs.each(function() {
        if (required) {
            $(this).attr('required', 'required');
        } else {
            $(this).removeAttr('required');
        }
    });
}

// Configuration du téléchargement de fichiers
function setupFileUpload() {
    const fileInput = $('#file-input');
    const uploadArea = $('#file-upload-area');
    
    // Événements de glisser-déposer
    uploadArea.on('dragover', function(e) {
        e.preventDefault();
        $(this).addClass('dragover');
    });
    
    uploadArea.on('dragleave', function(e) {
        e.preventDefault();
        $(this).removeClass('dragover');
    });
    
    uploadArea.on('drop', function(e) {
        e.preventDefault();
        $(this).removeClass('dragover');
        
        const files = e.originalEvent.dataTransfer.files;
        handleFiles(files);
    });
    
    // Clic sur la zone
    uploadArea.on('click', function() {
        fileInput.click();
    });
    
    // Sélection de fichiers
    fileInput.on('change', function() {
        handleFiles(this.files);
    });
}

// Gérer les fichiers sélectionnés
function handleFiles(files) {
    Array.from(files).forEach(file => {
        if (validateFile(file)) {
            uploadedFiles.push(file);
            displayUploadedFile(file);
        }
    });
}

// Valider un fichier
function validateFile(file) {
    const maxSize = 5 * 1024 * 1024; // 5MB
    const allowedTypes = ['application/pdf', 'application/msword', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'image/jpeg', 'image/png'];
    
    if (file.size > maxSize) {
        showAlert('warning', `Le fichier ${file.name} est trop volumineux (max 5MB)`);
        return false;
    }
    
    if (!allowedTypes.includes(file.type)) {
        showAlert('warning', `Le fichier ${file.name} n'est pas dans un format accepté`);
        return false;
    }
    
    return true;
}

// Afficher un fichier téléchargé
function displayUploadedFile(file) {
    const fileId = 'file-' + Date.now() + '-' + Math.random().toString(36).substr(2, 9);
    const fileSize = (file.size / 1024 / 1024).toFixed(2);
    const fileIcon = getFileIcon(file.type);
    
    const html = `
        <div class="uploaded-file" id="${fileId}">
            <div class="file-info">
                <div class="file-icon">
                    <i class="fas ${fileIcon}"></i>
                </div>
                <div>
                    <div class="fw-medium">${file.name}</div>
                    <div class="small text-muted">${fileSize} MB</div>
                </div>
            </div>
            <button type="button" class="btn btn-sm btn-outline-danger" onclick="removeFile('${fileId}', '${file.name}')">
                <i class="fas fa-times"></i>
            </button>
        </div>
    `;
    
    $('#uploaded-files').append(html);
}

// Supprimer un fichier
function removeFile(fileId, fileName) {
    $(`#${fileId}`).remove();
    uploadedFiles = uploadedFiles.filter(file => file.name !== fileName);
}

// Obtenir l'icône du fichier
function getFileIcon(fileType) {
    if (fileType.includes('pdf')) return 'fa-file-pdf';
    if (fileType.includes('word') || fileType.includes('document')) return 'fa-file-word';
    if (fileType.includes('image')) return 'fa-file-image';
    return 'fa-file';
}

// Générer le récapitulatif
function generateSummary() {
    const formData = new FormData($('#application-form')[0]);
    const typeSelected = formData.get('type_demandeur');
    
    let html = `
        <div class="row">
            <div class="col-md-6">
                <h6 class="text-primary mb-3">Informations du demandeur</h6>
    `;
    
    if (typeSelected === 'physique') {
        html += `
            <p><strong>Type:</strong> Personne physique</p>
            <p><strong>Nom:</strong> ${formData.get('prenom')} ${formData.get('nom')}</p>
            <p><strong>Email:</strong> ${formData.get('email')}</p>
            <p><strong>Téléphone:</strong> ${formData.get('telephone')}</p>
        `;
    } else {
        html += `
            <p><strong>Type:</strong> Personne morale</p>
            <p><strong>Raison sociale:</strong> ${formData.get('raison_sociale')}</p>
            <p><strong>Forme juridique:</strong> ${formData.get('forme_juridique')}</p>
            <p><strong>Email:</strong> ${formData.get('email_siege')}</p>
        `;
    }
    
    html += `
            </div>
            <div class="col-md-6">
                <h6 class="text-primary mb-3">Projet aquacole</h6>
                <p><strong>Dénomination:</strong> ${formData.get('denomination_projet')}</p>
                <p><strong>Type d'aquaculture:</strong> ${formData.get('type_aquaculture')}</p>
    `;
    
    if (formData.get('capacite_production')) {
        html += `<p><strong>Capacité:</strong> ${formData.get('capacite_production')} ${formData.get('unite_production')}</p>`;
    }
    
    if (formData.get('investissement_prevu')) {
        html += `<p><strong>Investissement:</strong> ${parseInt(formData.get('investissement_prevu')).toLocaleString()} DA</p>`;
    }
    
    html += `
            </div>
        </div>
        
        <h6 class="text-primary mb-3 mt-4">Documents joints</h6>
        <p>${uploadedFiles.length} document(s) joint(s):</p>
        <ul>
    `;
    
    uploadedFiles.forEach(file => {
        html += `<li>${file.name}</li>`;
    });
    
    html += '</ul>';
    
    $('#summary-content').html(html);
}

// Soumettre la demande
async function submitApplication() {
    if (!validateCurrentStep()) {
        return;
    }
    
    try {
        showLoading();
        
        // Préparer les données du formulaire
        const formData = new FormData($('#application-form')[0]);
        
        // Ajouter les fichiers
        uploadedFiles.forEach((file, index) => {
            formData.append(`documents[${index}]`, file);
        });
        
        // Soumettre la demande
        const response = await fetch(`${API_BASE_URL}/demandes.php`, {
            method: 'POST',
            body: formData
        });
        
        const result = await response.json();
        
        if (result.success) {
            showAlert('success', 'Votre demande a été soumise avec succès!');
            
            // Rediriger après un délai
            setTimeout(() => {
                window.location.href = 'map-concessions.html';
            }, 3000);
        } else {
            showAlert('danger', result.error || 'Erreur lors de la soumission');
        }
        
    } catch (error) {
        console.error('Erreur:', error);
        showAlert('danger', 'Erreur de connexion au serveur');
    } finally {
        hideLoading();
    }
}

// Fonctions utilitaires
function getZoneType(concession) {
    const terre = parseFloat(concession.superficie_terre || 0);
    const mer = parseFloat(concession.superficie_mer || 0);
    
    if (terre > 0 && mer > 0) return 'Zone mixte (terre + mer)';
    if (mer > 0) return 'Zone marine';
    return 'Zone terrestre';
}

function isValidEmail(email) {
    const re = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;
    return re.test(email);
}

function showLoading() {
    // Ajouter un overlay de chargement si nécessaire
    $('#submit-btn').prop('disabled', true).html('<i class="fas fa-spinner fa-spin me-2"></i>Envoi en cours...');
}

function hideLoading() {
    $('#submit-btn').prop('disabled', false).html('<i class="fas fa-paper-plane me-2"></i>Soumettre la demande');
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
    
    // Faire défiler vers le haut pour voir l'alerte
    $('html, body').animate({ scrollTop: 0 }, 500);
    
    // Auto-hide après 5 secondes pour les messages d'info
    if (type === 'info') {
        setTimeout(() => {
            $('.alert').fadeOut();
        }, 5000);
    }
}
