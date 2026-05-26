let count = 10;
let timer;

const callBtn = document.getElementById("callBtn");
const popup = document.getElementById("popup");
const countText = document.getElementById("count");
const cancelBtn = document.getElementById("cancelBtn");

callBtn.onclick = () => {
    popup.classList.remove("hidden");
    count = 10;
    countText.innerText = count;

    timer = setInterval(() => {
        count--;
        countText.innerText = count;

        if (count === 0) {
            clearInterval(timer);
            window.location.href = "tel:108";
        }
    }, 1000);
};

cancelBtn.onclick = () => {
    clearInterval(timer);
    popup.classList.add("hidden");
};