document.addEventListener('DOMContentLoaded', function() {
    console.log('Website loaded successfully!');
    
    const cards = document.querySelectorAll('.card');
    cards.forEach((card, index) => {
        card.style.animationDelay = `${index * 0.1}s`;
    });
    
    const hero = document.querySelector('.hero h2');
    if (hero) {
        hero.addEventListener('click', function() {
            this.style.color = this.style.color === 'rgb(102, 126, 234)' ? '#764ba2' : '#667eea';
        });
    }
});
