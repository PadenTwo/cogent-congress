#HR Appropriations Committee Headshot scraper

#Prompt to Generate
# I want to scrape all of the headshots off of the house of representetives 
# appropriations committee at this url 
# @https://appropriations.house.gov/about/membership  1) 
# I want the file names of the headshots to be have this format 
# xx-lastname-firstname where xx is the order in which the photos are saved, 
# first and last names can be found in the html. here is an example of one 
# html snippet <img src="/sites/evo-subsites/republicans-appropriations.
# house.gov/files/aguilar.jpg" class="member-photo" alt="Rep. Pete Aguilar" 
# title="photo of Rep. Pete Aguilar"> so if it were just this photo the file 
# would be saved in Database/headshots with the name 00-Aguilar-Pete. If you 
# need to look at the site to consider other details or how  previous coders 
# solved this task then do it

import requests
from bs4 import BeautifulSoup
import os
import re
from urllib.parse import urljoin, urlparse
import time

def clean_filename(name):
    """Clean and format filename from name"""
    # Remove common prefixes and clean up
    name = re.sub(r'^(Rep\.|Sen\.)\s*', '', name.strip())
    
    # Split into first and last name
    parts = name.split()
    if len(parts) >= 2:
        last_name = parts[-1]
        first_name = ' '.join(parts[:-1])
        return f"{last_name}-{first_name}"
    else:
        return name.replace(' ', '-')

def download_image(url, filepath):
    """Download image from URL to filepath"""
    try:
        response = requests.get(url, stream=True, timeout=30)
        response.raise_for_status()
        
        with open(filepath, 'wb') as f:
            for chunk in response.iter_content(chunk_size=8192):
                f.write(chunk)
        return True
    except Exception as e:
        print(f"Error downloading {url}: {e}")
        return False

def scrape_headshots():
    """Scrape headshots from House Appropriations Committee membership page"""
    
    # Create headshots directory if it doesn't exist
    headshots_dir = "Database/headshots"
    os.makedirs(headshots_dir, exist_ok=True)
    
    # URL of the membership page
    url = "https://appropriations.house.gov/about/membership"
    
    print(f"Scraping headshots from: {url}")
    
    try:
        # Get the page content
        headers = {
            'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36'
        }
        response = requests.get(url, headers=headers, timeout=30)
        response.raise_for_status()
        
        # Parse HTML
        soup = BeautifulSoup(response.content, 'html.parser')
        
        # Find all member photos
        # Look for images with class "member-photo" or similar patterns
        member_photos = []
        
        # Method 1: Look for images with member-photo class
        photos = soup.find_all('img', class_='member-photo')
        member_photos.extend(photos)
        
        # Method 2: Look for images with alt text containing "Rep."
        if not member_photos:
            photos = soup.find_all('img', alt=re.compile(r'Rep\.'))
            member_photos.extend(photos)
        
        # Method 3: Look for images in member sections
        if not member_photos:
            # Look for images near member names
            member_sections = soup.find_all(['div', 'section'], class_=re.compile(r'member|representative'))
            for section in member_sections:
                photos = section.find_all('img')
                member_photos.extend(photos)
        
        # Method 4: Look for any images that might be headshots
        if not member_photos:
            all_images = soup.find_all('img')
            for img in all_images:
                src = img.get('src', '')
                alt = img.get('alt', '')
                title = img.get('title', '')
                
                # Check if this looks like a member photo
                if (('member' in src.lower() or 'photo' in src.lower() or 
                     'Rep.' in alt or 'Rep.' in title or
                     any(name_word in alt.lower() for name_word in ['rep', 'representative', 'member'])) and
                    src.endswith(('.jpg', '.jpeg', '.png', '.gif'))):
                    member_photos.append(img)
        
        print(f"Found {len(member_photos)} potential member photos")
        
        # Process each photo
        downloaded_count = 0
        for i, img in enumerate(member_photos):
            src = img.get('src')
            alt = img.get('alt', '')
            title = img.get('title', '')
            
            if not src:
                continue
            
            # Get the full URL
            full_url = urljoin(url, src)
            
            # Extract name from alt text or title
            name = ''
            if alt:
                name = alt
            elif title:
                name = title
            else:
                # Try to find name in nearby text
                parent = img.parent
                if parent:
                    text_content = parent.get_text()
                    # Look for Rep. Name pattern
                    name_match = re.search(r'Rep\.\s+([A-Za-z\s]+)', text_content)
                    if name_match:
                        name = f"Rep. {name_match.group(1).strip()}"
            
            if not name:
                print(f"Skipping image {i+1}: No name found")
                continue
            
            # Clean the name for filename
            clean_name = clean_filename(name)
            
            # Create filename with zero-padded index
            filename = f"{i:02d}-{clean_name}.jpg"
            filepath = os.path.join(headshots_dir, filename)
            
            print(f"Downloading {i+1:02d}: {name} -> {filename}")
            
            # Download the image
            if download_image(full_url, filepath):
                downloaded_count += 1
                print(f"  ✓ Successfully downloaded: {filename}")
            else:
                print(f"  ✗ Failed to download: {filename}")
            
            # Small delay to be respectful to the server
            time.sleep(0.5)
        
        print(f"\nDownload complete! Successfully downloaded {downloaded_count} headshots to {headshots_dir}/")
        
        # List all downloaded files
        if downloaded_count > 0:
            print("\nDownloaded files:")
            for file in sorted(os.listdir(headshots_dir)):
                if file.endswith(('.jpg', '.jpeg', '.png', '.gif')):
                    print(f"  {file}")
        
    except Exception as e:
        print(f"Error scraping headshots: {e}")

if __name__ == "__main__":
    scrape_headshots()
