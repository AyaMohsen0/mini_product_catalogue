import { initializeApp } from 'https://www.gstatic.com/firebasejs/11.10.0/firebase-app.js';
import { getDatabase, ref, onValue, remove } from 'https://www.gstatic.com/firebasejs/11.10.0/firebase-database.js';
import { firebaseConfig } from './firebase-config.js';

const app = initializeApp(firebaseConfig);
const database = getDatabase(app);
const linksReference = ref(database, 'links');

const tableBody = document.getElementById('links-table-body');
const statusText = document.getElementById('status');
const fileCount = document.getElementById('file-count');

function formatDate(value) {
  if (typeof value !== 'number') return '—';
  return new Date(value).toLocaleString();
}

function makeCell(text, className = '') {
  const cell = document.createElement('td');
  cell.textContent = text;
  if (className) cell.className = className;
  return cell;
}

function renderLinks(links) {
  tableBody.replaceChildren();
  const entries = Object.entries(links || {});
  fileCount.textContent = `${entries.length} ${entries.length === 1 ? 'file' : 'files'}`;

  if (entries.length === 0) {
    const row = document.createElement('tr');
    const cell = makeCell('No uploaded files yet.', 'empty-state');
    cell.colSpan = 4;
    row.append(cell);
    tableBody.append(row);
    statusText.textContent = 'Waiting for the first upload.';
    return;
  }

  for (const [id, item] of entries) {
    const row = document.createElement('tr');
    const name = typeof item?.name === 'string' ? item.name : 'Unnamed file';
    const url = typeof item?.url === 'string' ? item.url : '';

    row.append(makeCell(name, 'file-name'));

    const downloadCell = document.createElement('td');
    if (url && /^https?:\/\//i.test(url)) {
      const link = document.createElement('a');
      link.className = 'download-link';
      link.href = url;
      link.target = '_blank';
      link.rel = 'noopener noreferrer';
      link.textContent = 'Open / Download';
      downloadCell.append(link);
    } else {
      downloadCell.textContent = 'Invalid or missing URL';
    }
    row.append(downloadCell);

    row.append(makeCell(formatDate(item?.uploadedAt)));

    const actionCell = document.createElement('td');
    const deleteButton = document.createElement('button');
    deleteButton.className = 'delete-button';
    deleteButton.type = 'button';
    deleteButton.textContent = 'Delete';
    deleteButton.addEventListener('click', async () => {
      const confirmed = window.confirm(`Delete the database record for "${name}"?`);
      if (!confirmed) return;

      deleteButton.disabled = true;
      deleteButton.textContent = 'Deleting…';
      try {
      // The lab asks to delete the link record from Realtime Database.
      // The actual file in Cloudinary is intentionally left untouched.
        await remove(ref(database, `links/${id}`));
      } catch (error) {
        console.error('Could not delete link record:', error);
        window.alert('Could not delete this record. Check your Firebase Database Rules.');
        deleteButton.disabled = false;
        deleteButton.textContent = 'Delete';
      }
    });
    actionCell.append(deleteButton);
    row.append(actionCell);
    tableBody.append(row);
  }

  statusText.textContent = 'Links are updating automatically from Realtime Database.';
}

onValue(
  linksReference,
  (snapshot) => renderLinks(snapshot.val()),
  (error) => {
    console.error('Realtime Database listener failed:', error);
    tableBody.replaceChildren();
    const row = document.createElement('tr');
    const cell = makeCell('Could not load links. Check your Firebase web configuration and Database Rules.', 'empty-state');
    cell.colSpan = 4;
    row.append(cell);
    tableBody.append(row);
    statusText.textContent = 'Firebase connection error.';
  },
);
