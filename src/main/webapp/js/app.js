/**
 * Grand Horizon Hotel Booking System - Frontend Helpers & Validation
 */
document.addEventListener('DOMContentLoaded', function () {
    initDateMinConstraints();
    initBookingPriceCalculator();
    initRegisterValidation();
    initConfirmPrompts();
    initAutoDismissAlerts();
});

function getTodayIso() {
    var now = new Date();
    var year = now.getFullYear();
    var month = String(now.getMonth() + 1).padStart(2, '0');
    var day = String(now.getDate()).padStart(2, '0');
    return year + '-' + month + '-' + day;
}

function addDaysIso(isoDate, days) {
    var parts = isoDate.split('-');
    var d = new Date(Number(parts[0]), Number(parts[1]) - 1, Number(parts[2]));
    d.setDate(d.getDate() + days);
    var year = d.getFullYear();
    var month = String(d.getMonth() + 1).padStart(2, '0');
    var day = String(d.getDate()).padStart(2, '0');
    return year + '-' + month + '-' + day;
}

function daysBetweenIso(startIso, endIso) {
    var s = startIso.split('-');
    var e = endIso.split('-');
    var start = Date.UTC(Number(s[0]), Number(s[1]) - 1, Number(s[2]));
    var end = Date.UTC(Number(e[0]), Number(e[1]) - 1, Number(e[2]));
    return Math.round((end - start) / 86400000);
}

function initDateMinConstraints() {
    var today = getTodayIso();
    var pairs = [
        { inId: 'searchCheckIn', outId: 'searchCheckOut' },
        { inId: 'checkIn', outId: 'checkOut' }
    ];

    pairs.forEach(function (pair) {
        var checkInEl = document.getElementById(pair.inId);
        var checkOutEl = document.getElementById(pair.outId);
        if (!checkInEl || !checkOutEl) {
            return;
        }
        checkInEl.setAttribute('min', today);
        if (checkInEl.value) {
            checkOutEl.setAttribute('min', addDaysIso(checkInEl.value, 1));
        } else {
            checkOutEl.setAttribute('min', addDaysIso(today, 1));
        }

        checkInEl.addEventListener('change', function () {
            if (checkInEl.value) {
                var minOut = addDaysIso(checkInEl.value, 1);
                checkOutEl.setAttribute('min', minOut);
                if (!checkOutEl.value || checkOutEl.value <= checkInEl.value) {
                    checkOutEl.value = minOut;
                }
            }
            checkOutEl.dispatchEvent(new Event('change'));
        });
    });
}

function initBookingPriceCalculator() {
    var form = document.getElementById('bookingForm');
    if (!form) {
        return;
    }

    var pricePerNight = parseFloat(form.getAttribute('data-price')) || 0;
    var maxCapacity = parseInt(form.getAttribute('data-capacity'), 10) || 1;
    var checkInEl = document.getElementById('checkIn');
    var checkOutEl = document.getElementById('checkOut');
    var guestsEl = document.getElementById('guests');
    var nightsDisplay = document.getElementById('nightsCount');
    var totalDisplay = document.getElementById('totalPrice');
    var subtotalDisplay = document.getElementById('subtotalText');
    var errorBox = document.getElementById('bookingClientError');
    var submitBtn = document.getElementById('confirmBookingBtn');

    function formatCurrency(amount) {
        return '\u20B9' + amount.toLocaleString('en-IN', {
            minimumFractionDigits: 2,
            maximumFractionDigits: 2
        });
    }

    function showError(msg) {
        if (!errorBox) {
            return;
        }
        if (msg) {
            errorBox.textContent = msg;
            errorBox.classList.remove('d-none');
        } else {
            errorBox.textContent = '';
            errorBox.classList.add('d-none');
        }
    }

    function recalculate() {
        var ci = checkInEl ? checkInEl.value : '';
        var co = checkOutEl ? checkOutEl.value : '';
        var guests = guestsEl ? parseInt(guestsEl.value, 10) : 1;
        var today = getTodayIso();

        var err = '';
        if (isNaN(guests) || guests < 1) {
            err = 'Please select at least 1 guest.';
        } else if (guests > maxCapacity) {
            err = 'Guest count exceeds room capacity (maximum ' + maxCapacity + ' guests).';
        }

        var nights = 0;
        if (ci && co) {
            if (ci < today) {
                err = 'Check-in date must be today or a future date.';
            } else {
                nights = daysBetweenIso(ci, co);
                if (nights <= 0) {
                    err = 'Check-out date must be after the check-in date.';
                    nights = 0;
                }
            }
        }

        if (nightsDisplay) {
            nightsDisplay.textContent = nights > 0 ? nights + (nights === 1 ? ' night' : ' nights') : '—';
        }

        var total = nights * pricePerNight;
        if (subtotalDisplay) {
            subtotalDisplay.textContent = nights > 0
                ? formatCurrency(pricePerNight) + ' × ' + nights + (nights === 1 ? ' night' : ' nights')
                : 'Select dates to calculate';
        }
        if (totalDisplay) {
            totalDisplay.textContent = formatCurrency(total);
        }

        showError(err);
        if (submitBtn) {
            submitBtn.disabled = Boolean(err) || nights <= 0;
        }
        return !err && nights > 0;
    }

    if (checkInEl) {
        checkInEl.addEventListener('change', recalculate);
    }
    if (checkOutEl) {
        checkOutEl.addEventListener('change', recalculate);
    }
    if (guestsEl) {
        guestsEl.addEventListener('input', recalculate);
        guestsEl.addEventListener('change', recalculate);
    }

    form.addEventListener('submit', function (e) {
        if (!recalculate()) {
            e.preventDefault();
        }
    });

    recalculate();
}

function initRegisterValidation() {
    var form = document.getElementById('registerForm');
    if (!form) {
        return;
    }
    form.addEventListener('submit', function (e) {
        var pass = document.getElementById('password');
        var confirm = document.getElementById('confirmPassword');
        var clientErr = document.getElementById('registerClientError');
        if (pass && confirm && pass.value !== confirm.value) {
            e.preventDefault();
            if (clientErr) {
                clientErr.textContent = 'Passwords do not match.';
                clientErr.classList.remove('d-none');
            }
            confirm.focus();
        } else if (clientErr) {
            clientErr.classList.add('d-none');
        }
    });
}

function initConfirmPrompts() {
    var forms = document.querySelectorAll('form[data-confirm]');
    forms.forEach(function (form) {
        form.addEventListener('submit', function (e) {
            var message = form.getAttribute('data-confirm');
            if (message && !window.confirm(message)) {
                e.preventDefault();
            }
        });
    });
}

function initAutoDismissAlerts() {
    var alerts = document.querySelectorAll('.alert-auto-dismiss');
    alerts.forEach(function (alertEl) {
        setTimeout(function () {
            if (window.bootstrap && window.bootstrap.Alert) {
                var instance = window.bootstrap.Alert.getOrCreateInstance(alertEl);
                instance.close();
            }
        }, 6000);
    });
}
