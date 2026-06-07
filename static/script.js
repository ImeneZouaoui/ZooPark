/*-----Manipulation des boutons de la video de la page d'accueil-----*/

const video = document.querySelector('.video');
const btnPlay = document.querySelector('.play_pause');
const btnVolume = document.querySelector('.volume_control');

if (video && btnPlay) { 
  btnPlay.addEventListener('click', () => {
    if (video.paused) {
      video.play();
      btnPlay.style.backgroundImage = "url('/static/pause.svg')";
    } else {
      video.pause();
      btnPlay.style.backgroundImage = "url('/static/play.svg')";
    }
  });
}

if (video && btnVolume) {
  btnVolume.addEventListener('click', () => {
    video.muted = !video.muted;
    if (video.muted) {
      btnVolume.style.backgroundImage = "url('/static/mute.svg')";
    } else {
      btnVolume.style.backgroundImage = "url('/static/volume.svg')";
    }
  });
}

/*---Manipulation navbar apràs scroll ---*/

const nav = document.querySelector('.nav_container');
if (nav) {
  window.addEventListener('scroll', () => {
    if (window.scrollY > 50) {
      nav.classList.add('scrolled');
    } else {
      nav.classList.remove('scrolled');
    }
  });
}

/*-------------------Manipulation du bouton du menu------------------*/

const burger = document.querySelector('.burger_menu');
const navItems = document.querySelector('.nav_items');

if (burger && navItems) {
  burger.addEventListener('click', () => {
    navItems.classList.toggle('active');
  });
}

/*--------------------------Espace employe-----------------------*/

document.querySelectorAll('.sidebar a[data-target]').forEach(link => {
    link.addEventListener('click', function (e) {
        e.preventDefault();
        const targetId = this.dataset.target;

        // cacher toutes les sections du main
        document.querySelectorAll('main section').forEach(sec => {
            sec.style.display = 'none';
        });

        // afficher la section ciblée
        const target = document.getElementById(targetId);
        if (target) {
            target.style.display = 'block';
        }
    });
});

const burger2 = document.querySelector('.burger_menu');
const sidebar = document.querySelector('.sidebar');

if (burger2 && sidebar) {
    burger2.addEventListener('click', () => {
        sidebar.classList.toggle('active');
    });
}

document.querySelectorAll('.btn-edt-espece').forEach(btn => {
    btn.addEventListener('click', function () {
        const targetId = this.dataset.target;
        const bloc = document.getElementById(targetId);
        if (!bloc) return;

        const isHidden = bloc.style.display === 'none' || bloc.style.display === '';
        bloc.style.display = isHidden ? 'block' : 'none';

        this.textContent = isHidden
            ? "Masquer l'emploi du temps"
            : "Afficher l'emploi du temps";
    });
});

document.querySelectorAll('.btn-animaux-espece').forEach(btn => {
    btn.addEventListener('click', function () {
        const targetId = this.dataset.target;
        const bloc = document.getElementById(targetId);
        if (!bloc) return;

        const isHidden = bloc.style.display === 'none' || bloc.style.display === '';
        bloc.style.display = isHidden ? 'block' : 'none';
        this.textContent = isHidden
            ? "Masquer les animaux"
            : "Afficher les animaux";
    });
});

document.querySelectorAll('.btn-gerer-activites').forEach(btn => {
    console.log('btn gerer trouvé', btn); // debug

    btn.addEventListener('click', function () {
        const targetId = this.dataset.target;
        console.log('clic sur', targetId); // debug

        const bloc = document.getElementById(targetId);
        console.log('bloc trouvé ?', bloc); // debug
        if (!bloc) return;

        const isHidden = bloc.style.display === 'none' || bloc.style.display === '';
        bloc.style.display = isHidden ? 'block' : 'none';
        this.textContent = isHidden
            ? "Masquer la gestion des activités"
            : "Gérer les activités";
    });
});

document.addEventListener('DOMContentLoaded', function () {
    const btnEdit = document.querySelector('.btn-edit-animal');
    const formBloc = document.querySelector('.form-update-animal');

    if (btnEdit && formBloc) {
        btnEdit.addEventListener('click', function () {
            const isHidden = formBloc.style.display === 'none' || formBloc.style.display === '';
            formBloc.style.display = isHidden ? 'block' : 'none';
            btnEdit.textContent = isHidden ? 'Annuler' : 'Modifier';
        });
    }
});

document.addEventListener('DOMContentLoaded', function () {
    const btnEdit = document.querySelector('.btn-edit-edit');
    const formBloc = document.querySelector('.form-update-fiche');

    if (btnEdit && formBloc) {
        btnEdit.addEventListener('click', function () {
            const isHidden = formBloc.style.display === 'none' || formBloc.style.display === '';
            formBloc.style.display = isHidden ? 'block' : 'none';
            btnEdit.textContent = isHidden ? 'Masquer le formulaire' : 'Modifier la fiche';
        });
    }
});

document.addEventListener('DOMContentLoaded', function () {
    // Onglets de la section statistiques
    document.querySelectorAll('.statistiques .onglets').forEach(ongletBarre => {
        const buttons = ongletBarre.querySelectorAll('.onglet-btn');
        const parentSection = ongletBarre.closest('.stat-section');

        buttons.forEach(btn => {
            btn.addEventListener('click', () => {
                const targetId = btn.dataset.target;

                buttons.forEach(b => b.classList.remove('active'));

                btn.classList.add('active');

                parentSection.querySelectorAll('.onglet-content').forEach(content => {
                    content.classList.remove('active');
                    content.style.display = 'none';
                });

                const target = parentSection.querySelector('#' + targetId);
                if (target) {
                    target.classList.add('active');
                    target.style.display = 'block';
                }
            });
        });

        parentSection.querySelectorAll('.onglet-content').forEach(content => {
            if (content.classList.contains('active')) {
                content.style.display = 'block';
            } else {
                content.style.display = 'none';
            }
        });
    });
});

